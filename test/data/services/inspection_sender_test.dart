import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_api_service.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';
import 'package:inmobarco_app/data/services/inspection_sender.dart';
import 'package:inmobarco_app/data/services/inspection_uploader.dart';

import '../../helpers/fake_inspection_server.dart';
import '../../helpers/inspection_fill.dart';

void main() {
  late Directory documents;
  late AppDatabase db;
  late InspectionDao dao;
  late InspectionMediaService media;
  late FakeInspectionServer server;
  late InspectionSender sender;
  late DateTime now;
  var extraSeq = 0;

  setUp(() async {
    documents = await Directory.systemTemp.createTemp('inspection_sender');
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 9, 15);
    dao = InspectionDao(
      db,
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
    media = InspectionMediaService(documentsDirectory: () async => documents);
    server = FakeInspectionServer();
    sender = InspectionSender(
      dao: dao,
      api: () async => InspectionApiService(
        Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = server,
      ),
      uploader: InspectionUploader(Dio()..httpClientAdapter = server),
      media: media,
      clock: () => DateTime.utc(2026, 12, 10, 15),
    );
  });

  tearDown(() async {
    await db.close();
    if (await documents.exists()) await documents.delete(recursive: true);
  });

  /// Finalizado, con [extraPhotos] fotos libres de más, sus archivos en
  /// disco y "Enviar" tocado.
  Future<String> queuedReport({int extraPhotos = 0, int advisorId = 7}) async {
    final id = await dao.createReport(
      advisorId: advisorId,
      reportType: InspectionReportType.moveIn,
      propertyLabel: 'Apto 302',
    );
    await fillChecklist(dao, id);
    for (var i = 0; i < extraPhotos; i++) {
      await dao.insertPhoto(testPhoto(id, 'extra${++extraSeq}'));
    }
    await dao.completeReport(id);
    await media.init();
    for (final photo in await dao.getPhotos(id)) {
      final file = media.fileFor(photo.media.localPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(Uint8List(photo.media.sizeBytes));
    }
    await dao.queueForSend(id);
    return id;
  }

  Future<InspectionSendResult> send(
    String id, {
    bool Function()? isCancelled,
    List<InspectionSendProgress>? progress,
  }) => sender.send(
    id,
    advisorId: 7,
    isCancelled: isCancelled,
    onProgress: progress?.add,
  );

  Future<InspectionReport> report(String id) async =>
      (await dao.getReport(id))!;

  Future<int> photoCount(String id) async => (await dao.getPhotos(id)).length;

  Directory folder(String id) =>
      Directory('${documents.path}/${InspectionConstants.mediaRootDir}/$id');

  group('a full send', () {
    test('PUT, photos, confirm and submit; then the photos go', () async {
      final id = await queuedReport();
      final total = await photoCount(id);
      final progress = <InspectionSendProgress>[];

      expect(
        await send(id, progress: progress),
        InspectionSendResult.submitted,
      );

      final r = await report(id);
      expect(r.syncStatus, InspectionSyncStatus.submitted);
      expect(r.syncedAt, DateTime.utc(2026, 12, 10, 15, 41, 2));
      expect(r.remoteRevision, 1);
      expect(r.syncError, isNull);
      expect(server.reports[id]!.status, 'submitted');
      expect(server.r2, hasLength(total));
      expect(server.r2.values.toSet(), {500000});
      expect(server.log.first, 'PUT /inspections/$id');
      expect(server.log.last, 'POST /inspections/$id/submit');

      // R2: solo la firma de la URL, nunca el token; bytes binarios.
      for (final headers in server.r2Headers) {
        expect(headers.containsKey('Authorization'), isFalse);
        expect(headers['Content-Type'], 'image/jpeg');
      }
      // Avanza foto a foto, sin retroceder.
      expect(progress.first.confirmed, 0);
      expect(progress.last.confirmed, total);
      expect(progress.last.total, total);
      final steps = [for (final p in progress) p.confirmed];
      expect(steps.toSet(), containsAll(List.generate(total + 1, (i) => i)));
      for (var i = 1; i < steps.length; i++) {
        expect(steps[i], greaterThanOrEqualTo(steps[i - 1]));
      }

      // Las fotos del teléfono se borran; el registro queda.
      expect(await folder(id).exists(), isFalse);
      expect(await photoCount(id), total);
      expect(
        (await dao.getPhotos(id)).map((p) => p.media.uploadStatus).toSet(),
        {InspectionUploadStatus.confirmed},
      );
    });

    test('photos go in batches of 20', () async {
      final id = await queuedReport(extraPhotos: 20);
      expect(await photoCount(id), greaterThan(20));
      expect(await send(id), InspectionSendResult.submitted);
      expect(server.log.where((l) => l.endsWith('/upload-urls')), hasLength(2));
      expect(server.log.where((l) => l.endsWith('/confirm')), hasLength(2));
    });

    test('an expired URL is asked for again', () async {
      final id = await queuedReport();
      server.r2Forbidden = 1;
      expect(await send(id), InspectionSendResult.submitted);
      expect(server.log.where((l) => l.endsWith('/upload-urls')), hasLength(2));
    });

    test('URLs about to expire are not used', () async {
      final id = await queuedReport();
      server.expiresAt = DateTime.utc(2026, 12, 10, 15, 0, 10);
      expect(await send(id), InspectionSendResult.retryLater);
      expect(server.r2Uploads, 0);
      expect((await report(id)).syncError, 'No se pudieron subir las fotos.');
    });

    test('a size mismatch uploads the photo again', () async {
      final id = await queuedReport();
      server.sizeMismatches = 1;
      expect(await send(id), InspectionSendResult.submitted);
      expect(server.r2Uploads, await photoCount(id) + 1);
    });

    test('photos missing at submit are uploaded and submit retried', () async {
      final id = await queuedReport();
      // Una confirmación que se perdió: el servidor no la tiene.
      server.forced['POST /inspections/$id/submit'] = () =>
          FakeInspectionServer.json(409, {
            'detail': {
              'message': 'Faltan fotos por subir',
              'pending_media_ids': [server.reports[id]!.media.keys.first],
            },
          });
      expect(await send(id), InspectionSendResult.submitted);
      expect(server.log.where((l) => l.endsWith('/submit')), hasLength(2));
    });
  });

  group('interruptions', () {
    test('offline: stays queued and counts the attempt', () async {
      final id = await queuedReport();
      server.offline = true;
      expect(await send(id), InspectionSendResult.retryLater);
      var r = await report(id);
      expect(r.syncStatus, InspectionSyncStatus.queued);
      expect(r.syncAttempts, 1);
      expect(r.syncError, 'Sin conexión con el servidor.');
      expect(await folder(id).exists(), isTrue);

      server.offline = false;
      expect(await send(id), InspectionSendResult.submitted);
      r = await report(id);
      expect(r.syncAttempts, 0);
      expect(r.syncError, isNull);
    });

    test('cut mid-upload: the next attempt skips what arrived', () async {
      final id = await queuedReport();
      final total = await photoCount(id);
      server.r2OfflineAfter = 3;

      expect(await send(id), InspectionSendResult.retryLater);
      var r = await report(id);
      expect(r.syncStatus, InspectionSyncStatus.receiving);
      expect(r.syncError, 'Sin conexión al subir las fotos.');
      // Las 3 que subieron se confirmaron antes de rendirse.
      expect(server.reports[id]!.confirmed, hasLength(3));
      expect(
        (await dao.getPhotos(id)).where(
          (p) => p.media.uploadStatus == InspectionUploadStatus.confirmed,
        ),
        hasLength(3),
      );

      server.r2OfflineAfter = null;
      expect(await send(id), InspectionSendResult.submitted);
      expect(server.r2Uploads, total, reason: 'none uploaded twice');
    });

    test('a lost submit response: the PUT says delivered', () async {
      final id = await queuedReport();
      expect(await send(id), InspectionSendResult.submitted);
      // El teléfono no se enteró: sigue en cola.
      await (db.update(
        db.inspectionReports,
      )..where((r) => r.id.equals(id))).write(
        const InspectionReportsCompanion(
          syncStatus: Value(InspectionSyncStatus.receiving),
        ),
      );

      expect(await send(id), InspectionSendResult.submitted);
      expect(server.log.reversed.take(2).toList(), [
        'POST /inspections/$id/submit',
        'PUT /inspections/$id',
      ]);
      expect((await report(id)).syncStatus, InspectionSyncStatus.submitted);
    });

    test('cancelled (session changed): nothing recorded', () async {
      final id = await queuedReport();
      expect(
        await send(id, isCancelled: () => true),
        InspectionSendResult.stopped,
      );
      expect(server.log, isEmpty);
      final r = await report(id);
      expect(r.syncAttempts, 0);
      expect(r.syncError, isNull);
    });

    test('a 401 that reaches here stops quietly', () async {
      final id = await queuedReport();
      server.forced['PUT /inspections/$id'] = () =>
          FakeInspectionServer.json(401, {'detail': 'token_invalid'});
      expect(await send(id), InspectionSendResult.stopped);
      expect((await report(id)).syncAttempts, 0);
    });

    test('the server failing is retried later', () async {
      final id = await queuedReport();
      server.forced['PUT /inspections/$id'] = () =>
          FakeInspectionServer.json(500, {'detail': 'boom'});
      expect(await send(id), InspectionSendResult.retryLater);
      expect(
        (await report(id)).syncError,
        'El servidor no respondió como se esperaba.',
      );
    });
  });

  group('outcomes that leave the queue', () {
    test('withdrawn by the office', () async {
      final id = await queuedReport();
      server.forced['PUT /inspections/$id'] = () => FakeInspectionServer.json(
        409,
        {'detail': 'El inventario fue dado de baja'},
      );
      expect(await send(id), InspectionSendResult.withdrawn);
      expect((await report(id)).syncStatus, InspectionSyncStatus.withdrawn);
      expect(await folder(id).exists(), isTrue, reason: 'not delivered');
    });

    test('data the server rejects', () async {
      final id = await queuedReport();
      server.forced['PUT /inspections/$id'] = () => FakeInspectionServer.json(
        400,
        {'detail': 'Tipos de sección inválidos o inactivos: piscina'},
      );
      expect(await send(id), InspectionSendResult.failed);
      final r = await report(id);
      expect(r.syncStatus, InspectionSyncStatus.local);
      expect(
        r.syncError,
        'El servidor rechazó los datos: Tipos de sección inválidos o '
        'inactivos: piscina',
      );
      expect(await dao.reportsToSync(7), isEmpty);
    });

    test('incomplete for the server', () async {
      final id = await queuedReport();
      server.forced['POST /inspections/$id/submit'] = () =>
          FakeInspectionServer.json(400, {
            'detail': {
              'message': 'El inventario está incompleto',
              'areas': ['Sala'],
              'items': [],
              'access': ['keys_count'],
              'general_missing': false,
            },
          });
      expect(await send(id), InspectionSendResult.failed);
      expect(
        (await report(id)).syncError,
        'El servidor ve el inventario incompleto: secciones sin fotos: Sala, '
        'faltan los conteos de llaves y accesos.',
      );
    });

    test('a photo file missing on the phone', () async {
      final id = await queuedReport();
      final photo = (await dao.getPhotos(id)).first;
      await media.fileFor(photo.media.localPath).delete();
      expect(await send(id), InspectionSendResult.failed);
      expect(
        (await report(id)).syncError,
        'Falta el archivo de la foto ${photo.label} en el teléfono.',
      );
    });
  });

  test('only queued reports of the advisor are sent', () async {
    final other = await queuedReport(advisorId: 8);
    expect(await send(other), InspectionSendResult.skipped);
    final id = await queuedReport();
    await dao.reopenReport(id);
    expect(await send(id), InspectionSendResult.skipped);
    expect(await send('gone'), InspectionSendResult.skipped);
    expect(server.log, isEmpty);
  });

  test('isDue waits longer after each failure', () async {
    final id = await queuedReport();
    final base = DateTime.utc(2026, 12, 10, 15);
    final r = await report(id);
    expect(InspectionSender.isDue(r, base), isTrue, reason: 'no failures');
    InspectionReport after(int attempts) =>
        r.copyWith(syncAttempts: attempts, lastSyncAttemptAt: Value(base));
    expect(InspectionSender.isDue(after(1), base), isFalse);
    expect(
      InspectionSender.isDue(after(1), base.add(const Duration(minutes: 1))),
      isTrue,
    );
    expect(
      InspectionSender.isDue(after(3), base.add(const Duration(minutes: 4))),
      isFalse,
    );
    expect(
      InspectionSender.isDue(after(9), base.add(const Duration(minutes: 29))),
      isFalse,
    );
    expect(
      InspectionSender.isDue(after(9), base.add(const Duration(minutes: 30))),
      isTrue,
    );
  });
}
