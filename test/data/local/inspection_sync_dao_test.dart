import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';

import '../../helpers/inspection_fill.dart';

/// Estado del envío a la API (etapa 4, bloque A).
void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 9, 15);
    dao = InspectionDao(
      db,
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
  });

  tearDown(() => db.close());

  Future<String> newReport({int advisorId = 7}) => dao.createReport(
    advisorId: advisorId,
    reportType: InspectionReportType.moveIn,
    propertyLabel: 'Apto 302',
  );

  /// Finalizado, con sus fotos.
  Future<String> completedReport({int advisorId = 7}) async {
    final id = await newReport(advisorId: advisorId);
    await fillChecklist(dao, id);
    await dao.completeReport(id);
    return id;
  }

  Future<InspectionReport> report(String id) async =>
      (await dao.getReport(id))!;

  Future<Map<String, String>> uploadStatus(String id) async => {
    for (final p in await dao.getPhotos(id)) p.media.id: p.media.uploadStatus,
  };

  Matcher throwsInspection(InspectionError error) => throwsA(
    isA<InspectionException>().having((e) => e.error, 'error', error),
  );

  test('a new report is local, with its photos local', () async {
    final id = await completedReport();
    final r = await report(id);
    expect(r.syncStatus, InspectionSyncStatus.local);
    expect(r.syncAttempts, 0);
    expect(r.remoteRevision, isNull);
    expect(r.syncError, isNull);
    expect((await uploadStatus(id)).values.toSet(), {
      InspectionUploadStatus.local,
    });
  });

  test('reportsToSync: completed and not delivered, oldest first', () async {
    final draft = await newReport();
    final first = await completedReport();
    final second = await completedReport();
    final submitted = await completedReport();
    await dao.markSubmitted(submitted, DateTime.utc(2026, 12, 10));
    await completedReport(advisorId: 8);

    final ids = [for (final r in await dao.reportsToSync(7)) r.id];
    expect(ids, [first, second]);
    expect(ids, isNot(contains(draft)));
  });

  test('countUnsent counts drafts and undelivered reports', () async {
    expect(await dao.countUnsent(7), 0);
    await newReport();
    await completedReport(); // Finalizado, sin enviar.
    final receiving = await completedReport();
    await dao.markReceived(receiving, revision: 1, pendingMediaIds: const []);
    final submitted = await completedReport();
    await dao.markSubmitted(submitted, DateTime.utc(2026, 12, 10));
    final withdrawn = await completedReport();
    await dao.markWithdrawn(withdrawn);
    await newReport(advisorId: 8);

    expect(await dao.countUnsent(7), 3);
  });

  test('markReceived follows the server pending list', () async {
    final id = await completedReport();
    final media = (await uploadStatus(id)).keys.toList();
    expect(media.length, greaterThan(2));

    await dao.markReceived(id, revision: 1, pendingMediaIds: media.skip(1));
    var r = await report(id);
    expect(r.syncStatus, InspectionSyncStatus.receiving);
    expect(r.remoteRevision, 1);
    var status = await uploadStatus(id);
    expect(status[media.first], InspectionUploadStatus.confirmed);
    expect(media.skip(1).map((m) => status[m]).toSet(), {
      InspectionUploadStatus.local,
    });

    // Un PUT repetido puede volver a pedir una foto (cambió su archivo).
    await dao.markReceived(id, revision: 2, pendingMediaIds: [media.first]);
    status = await uploadStatus(id);
    expect(status[media.first], InspectionUploadStatus.local);
    expect(status[media[1]], InspectionUploadStatus.confirmed);
    r = await report(id);
    expect(r.remoteRevision, 2);
  });

  test('confirmed and pending photos', () async {
    final id = await completedReport();
    final media = (await uploadStatus(id)).keys.toList();
    await dao.markReceived(id, revision: 1, pendingMediaIds: media);

    await dao.markMediaConfirmed(id, [media[0], media[1], 'other-report']);
    var status = await uploadStatus(id);
    expect(status[media[0]], InspectionUploadStatus.confirmed);
    expect(status[media[1]], InspectionUploadStatus.confirmed);
    expect(status[media[2]], InspectionUploadStatus.local);
    final photo = (await dao.getPhotos(id)).first.media;
    expect(photo.uploadedAt, isNotNull);

    await dao.markMediaPending(id, [media[1]]);
    status = await uploadStatus(id);
    expect(status[media[1]], InspectionUploadStatus.local);
  });

  test('markSubmitted delivers the report and all its photos', () async {
    final id = await completedReport();
    await dao.markReceived(id, revision: 3, pendingMediaIds: const []);
    await dao.markSubmitted(id, DateTime.parse('2026-12-10T15:41:02Z'));

    final r = await report(id);
    expect(r.syncStatus, InspectionSyncStatus.submitted);
    expect(r.syncedAt, DateTime.utc(2026, 12, 10, 15, 41, 2));
    expect((await uploadStatus(id)).values.toSet(), {
      InspectionUploadStatus.confirmed,
    });
    await expectLater(
      dao.reopenReport(id),
      throwsInspection(InspectionError.alreadySynced),
    );
    await expectLater(
      dao.markReceived(id, revision: 4, pendingMediaIds: const []),
      throwsInspection(InspectionError.alreadySynced),
    );
  });

  test('a withdrawn report cannot be reopened or sent', () async {
    final id = await completedReport();
    await dao.markWithdrawn(id);
    expect((await report(id)).syncStatus, InspectionSyncStatus.withdrawn);
    expect(await dao.reportsToSync(7), isEmpty);
    await expectLater(
      dao.reopenReport(id),
      throwsInspection(InspectionError.alreadySynced),
    );
  });

  test('reopening a received report sends it again from the start', () async {
    final id = await completedReport();
    await dao.recordSyncFailure(id, 'Sin conexión con el servidor');
    await dao.markReceived(id, revision: 1, pendingMediaIds: const []);
    await dao.recordSyncFailure(id, 'Sin conexión con el servidor');

    await dao.reopenReport(id);
    var r = await report(id);
    expect(r.status, InspectionStatus.draft);
    expect(r.syncStatus, InspectionSyncStatus.local);
    expect(r.syncAttempts, 0);
    expect(r.syncError, isNull);
    expect(r.remoteRevision, 1, reason: 'kept for reference');

    // En borrador no se marca nada del envío.
    await expectLater(
      dao.markReceived(id, revision: 2, pendingMediaIds: const []),
      throwsInspection(InspectionError.notCompleted),
    );
    await dao.completeReport(id);
    expect([for (final r in await dao.reportsToSync(7)) r.id], [id]);
    r = await report(id);
    expect(r.syncStatus, InspectionSyncStatus.local);
  });

  test('failures count attempts; a step that works clears them', () async {
    final id = await completedReport();
    final updatedAt = (await report(id)).updatedAt;
    await dao.recordSyncFailure(id, 'Sin conexión con el servidor');
    await dao.recordSyncFailure(id, 'Error 500 del servidor');
    var r = await report(id);
    expect(r.syncAttempts, 2);
    expect(r.syncError, 'Error 500 del servidor');
    expect(r.lastSyncAttemptAt, isNotNull);
    expect(r.syncStatus, InspectionSyncStatus.local);

    await dao.markReceived(id, revision: 1, pendingMediaIds: const []);
    r = await report(id);
    expect(r.syncAttempts, 0);
    expect(r.syncError, isNull);
    expect(r.updatedAt, updatedAt, reason: 'the content did not change');

    await dao.recordSyncFailure('gone', 'x'); // No falla.
  });
}
