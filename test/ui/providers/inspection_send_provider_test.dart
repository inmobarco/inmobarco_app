import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_sender.dart';
import 'package:inmobarco_app/ui/providers/inspection_send_provider.dart';

import '../../helpers/inspection_fill.dart';

/// Registra los envíos y responde lo que se le diga; puede quedarse
/// esperando a [gate].
class _FakeSender implements InspectionSender {
  _FakeSender(this.dao);

  final InspectionDao dao;
  final sent = <String>[];
  final results = <String, InspectionSendResult>{};
  Completer<void>? gate;

  @override
  Future<InspectionSendResult> send(
    String reportId, {
    required int advisorId,
    bool Function()? isCancelled,
    void Function(InspectionSendProgress progress)? onProgress,
  }) async {
    sent.add(reportId);
    onProgress?.call(const InspectionSendProgress(1, 3));
    await gate?.future;
    if (isCancelled?.call() ?? false) return InspectionSendResult.stopped;
    final result = results[reportId] ?? InspectionSendResult.submitted;
    if (result == InspectionSendResult.submitted) {
      await dao.markSubmitted(reportId, DateTime.utc(2026, 12, 10));
    } else if (result == InspectionSendResult.retryLater) {
      await dao.recordSyncFailure(reportId, 'Sin conexión con el servidor.');
    }
    return result;
  }
}

void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late _FakeSender sender;
  late InspectionSendProvider provider;
  late DateTime now;
  int? advisor;
  var session = true;
  late ValueNotifier<int> sessionChanges;
  late StreamController<List<ConnectivityResult>> network;

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 10, 15);
    dao = InspectionDao(
      db,
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
    sender = _FakeSender(dao);
    advisor = 7;
    session = true;
    sessionChanges = ValueNotifier(0);
    network = StreamController.broadcast();
    provider = InspectionSendProvider(
      dao: dao,
      sender: sender,
      advisorId: () => advisor,
      hasSession: () async => session,
      sessionChanges: sessionChanges,
      connectivity: network.stream,
      clock: () => now,
    );
  });

  tearDown(() async {
    provider.dispose();
    await network.close();
    await db.close();
  });

  Future<String> completedReport({int advisorId = 7}) async {
    final id = await dao.createReport(
      advisorId: advisorId,
      reportType: InspectionReportType.moveIn,
      propertyLabel: 'Apto 302',
    );
    await fillChecklist(dao, id);
    await dao.completeReport(id);
    return id;
  }

  Future<InspectionReport> report(String id) async =>
      (await dao.getReport(id))!;

  test('"Enviar" queues the report and sends it now', () async {
    final id = await completedReport();
    final seen = <String?>[];
    provider.addListener(() => seen.add(provider.sendingReportId));

    await provider.requestSend(id);

    expect(sender.sent, [id]);
    expect((await report(id)).syncStatus, InspectionSyncStatus.submitted);
    expect(seen, containsAllInOrder([id, null]));
    expect(provider.sendingReportId, isNull);
    expect(provider.progress, isNull);
  });

  test('"Enviar" on a draft is refused', () async {
    final id = await dao.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveIn,
      propertyLabel: 'Apto',
    );
    await expectLater(
      provider.requestSend(id),
      throwsA(isA<InspectionException>()),
    );
    expect(sender.sent, isEmpty);
  });

  test('automatic retries wait; "Enviar" does not', () async {
    final id = await completedReport();
    await dao.queueForSend(id);
    await dao.recordSyncFailure(id, 'Sin conexión con el servidor.');

    await provider.sendPending();
    expect(sender.sent, isEmpty, reason: 'failed a moment ago');

    now = now.add(const Duration(minutes: 2));
    await provider.sendPending();
    expect(sender.sent, [id]);

    final other = await completedReport();
    await dao.queueForSend(other);
    await dao.recordSyncFailure(other, 'Sin conexión con el servidor.');
    await provider.requestSend(other);
    expect(sender.sent, [id, other]);
  });

  test('only the advisor of the session, and only with a session', () async {
    final mine = await completedReport();
    final theirs = await completedReport(advisorId: 8);
    await dao.queueForSend(mine);
    await dao.queueForSend(theirs);

    session = false;
    await provider.sendPending();
    advisor = null;
    session = true;
    await provider.sendPending();
    expect(sender.sent, isEmpty);

    advisor = 7;
    await provider.sendPending();
    expect(sender.sent, [mine]);
  });

  test('triggers: start, session loaded and network back', () async {
    final id = await completedReport();
    await dao.queueForSend(id);
    advisor = null; // La sesión guardada todavía no carga.

    provider.startListening();
    await pumpEventQueue();
    expect(sender.sent, isEmpty);

    advisor = 7;
    sessionChanges.value++;
    await pumpEventQueue();
    expect(sender.sent, [id]);

    final next = await completedReport();
    await dao.queueForSend(next);
    network.add([ConnectivityResult.none]);
    await pumpEventQueue();
    expect(sender.sent, [id], reason: 'still offline');
    network.add([ConnectivityResult.mobile]);
    await pumpEventQueue();
    expect(sender.sent, [id, next]);

    provider.stopListening();
  });

  test('a retryLater stops the round; the rest wait', () async {
    final first = await completedReport();
    final second = await completedReport();
    await dao.queueForSend(first);
    await dao.queueForSend(second);
    sender.results[first] = InspectionSendResult.retryLater;

    await provider.sendPending();
    expect(sender.sent, [first]);
  });

  test('one send at a time; calls meanwhile check the queue again', () async {
    final first = await completedReport();
    await dao.queueForSend(first);
    sender.gate = Completer();

    final run = provider.sendPending();
    await pumpEventQueue();
    expect(provider.isSending(first), isTrue);
    expect(provider.progress?.confirmed, 1);

    final second = await completedReport();
    final request = provider.requestSend(second);
    expect(identical(provider.sendPending(), run), isTrue);
    sender.gate!.complete();
    await Future.wait([run, request]);

    expect(sender.sent, [first, second]);
  });

  test('a logout during a send cancels it', () async {
    final id = await completedReport();
    await dao.queueForSend(id);
    sender.gate = Completer();
    final run = provider.sendPending();
    await pumpEventQueue();
    advisor = null;
    sender.gate!.complete();
    await run;
    expect((await report(id)).syncStatus, InspectionSyncStatus.queued);
  });
}
