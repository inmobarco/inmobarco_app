import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';
import 'package:inmobarco_app/domain/models/inspection_photo_link.dart';
import 'package:inmobarco_app/domain/models/inspection_property.dart';
import 'package:inmobarco_app/ui/providers/inspection_provider.dart';

import '../../helpers/fake_inspection_media.dart';
import '../../helpers/inspection_fill.dart';

void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late FakeInspectionMedia media;
  late FakeDeviceStorage storage;
  late InspectionProvider provider;
  late String reportId;
  var insertSeq = 0;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = InspectionDao(db);
    media = FakeInspectionMedia();
    storage = FakeDeviceStorage();
    provider = InspectionProvider(dao: dao, media: media, storage: storage);
    insertSeq = 0;
    reportId = await provider.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveIn,
      property: const InspectionPropertySelection(label: 'Apto 101'),
    );
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
  });

  Future<InspectionArea> area(String type, {String? report}) async =>
      (await dao.getAreas(
        report ?? reportId,
      )).firstWhere((a) => a.areaType == type);

  /// Entrega una foto como lo hace la cámara.
  Future<CaptureOutcome> shoot({String? areaId, String? report}) async =>
      provider.addShot(
        reportId: report ?? reportId,
        areaId: areaId ?? (await area('cocina', report: report)).id,
        tempPath: '/cache/CAP_${DateTime.now().microsecondsSinceEpoch}.jpg',
        capturedAt: DateTime.now(),
      );

  /// Inserta una foto ya guardada, sin pasar por la cola.
  Future<void> insertDirect(String areaId, {String? report}) => dao.insertPhoto(
    NewInspectionPhoto(
      id: 'direct${++insertSeq}',
      reportId: report ?? reportId,
      areaId: areaId,
      localPath: 'inspections/x/direct$insertSeq.jpg',
      width: 2048,
      height: 1536,
      sizeBytes: 1000,
      sha256: 'a' * 64,
      capturedAt: DateTime.utc(2026, 12, 9),
      tzOffsetMinutes: -300,
    ),
  );

  /// Deja el inventario listo para finalizar.
  Future<void> fillRequired() => fillChecklist(dao, reportId);

  /// Detiene la cola antes de comprimir hasta que se complete el gate.
  Completer<void> holdQueue() {
    final gate = Completer<void>();
    media.beforeProcess = (_) => gate.future;
    return gate;
  }

  group('queue', () {
    test('a shot is stashed, compressed and stored with its data', () async {
      final capturedAt = DateTime.now();
      final outcome = await provider.addShot(
        reportId: reportId,
        areaId: (await area('sala')).id,
        tempPath: '/cache/CAP_1.jpg',
        capturedAt: capturedAt,
      );
      expect(outcome, CaptureOutcome.queued);
      await provider.waitUntilSaved(reportId);

      final photo = (await dao.getPhotos(reportId)).single;
      expect(photo.media.id, 'media1');
      expect(photo.label, 'sala_1');
      expect(photo.media.localPath, 'inspections/$reportId/media1.jpg');
      expect(photo.media.capturedAt, capturedAt.toUtc());
      expect(photo.media.capturedAt.isUtc, isTrue);
      expect(photo.media.tzOffsetMinutes, capturedAt.timeZoneOffset.inMinutes);
      expect(media.discardedPending, ['media1']);
      expect(media.pending[reportId], isEmpty);
      expect(provider.isSaving(reportId), isFalse);
    });

    test('keeps shooting while photos are saved one at a time', () async {
      final gate = holdQueue();
      final cocina = await area('cocina');
      for (var i = 0; i < 3; i++) {
        expect(await shoot(areaId: cocina.id), CaptureOutcome.queued);
      }
      expect(provider.pendingCount(reportId), 3);
      expect(provider.pendingCountForArea(cocina.id), 3);
      expect(provider.isSaving(reportId), isTrue);
      expect(await dao.countPhotos(reportId), 0);

      gate.complete();
      await provider.waitUntilSaved(reportId);
      expect(media.processed, ['media1', 'media2', 'media3']);
      final photos = await dao.getPhotos(reportId);
      expect(
        [for (final p in photos) p.label],
        ['cocina_1', 'cocina_2', 'cocina_3'],
      );
      expect(provider.pendingCount(reportId), 0);
    });

    test('the limit counts photos still in the queue', () async {
      final cocina = await area('cocina');
      for (var i = 0; i < InspectionConstants.maxPhotosPerReport - 1; i++) {
        await insertDirect(cocina.id);
      }
      final gate = holdQueue();
      expect(await shoot(), CaptureOutcome.queued);
      expect(await provider.remainingPhotos(reportId), 0);

      expect(await shoot(), CaptureOutcome.limitReached);
      expect(media.discardedTemps, hasLength(1));
      gate.complete();
      await provider.waitUntilSaved(reportId);
      expect(
        await dao.countPhotos(reportId),
        InspectionConstants.maxPhotosPerReport,
      );
    });

    test('a completed report refuses new shots', () async {
      await fillRequired();
      await provider.complete(reportId);
      expect(await shoot(), CaptureOutcome.notDraft);
      expect(media.discardedTemps, hasLength(1));
      expect(media.pending[reportId] ?? const [], isEmpty);
    });

    test('a compression failure drops the shot and reports it', () async {
      final errors = <String>[];
      final sub = provider.captureErrors.listen(errors.add);
      media.processError = const InspectionMediaException('boom');

      expect(await shoot(), CaptureOutcome.queued);
      await provider.waitUntilSaved(reportId);
      await Future<void>.delayed(Duration.zero);

      expect(await dao.countPhotos(reportId), 0);
      expect(media.discardedPending, ['media1']);
      expect(errors, [reportId]);
      await sub.cancel();
    });

    test('a shot of a section deleted meanwhile is dropped quietly', () async {
      final errors = <String>[];
      final sub = provider.captureErrors.listen(errors.add);
      final room = await provider.addArea(
        reportId,
        InspectionAreaCatalog.find('habitacion')!,
      );
      final gate = holdQueue();
      await shoot(); // Cocina: se está guardando.
      await shoot(areaId: room); // En cola.

      await provider.deleteArea(room);
      expect(media.discardedPending, ['media2']);
      gate.complete();
      await provider.waitUntilSaved(reportId);

      expect(await dao.countPhotos(reportId), 1);
      expect(errors, isEmpty);
      await sub.cancel();
    });

    test('complete waits for the queue before checking sections', () async {
      final filled = await fillChecklist(dao, reportId);
      final gate = holdQueue();
      await shoot();
      final completing = provider.complete(reportId);
      gate.complete();
      await completing;
      expect(
        (await dao.getReport(reportId))!.status,
        InspectionStatus.completed,
      );
      final photos = await dao.getPhotos(reportId);
      expect(photos, hasLength(filled.length + 1));
      // Se guardó antes de finalizar: tiene su etiqueta guardada.
      expect(photos.every((p) => p.media.label != null), isTrue);
    });

    test('deleteReport empties its queue and removes its folder', () async {
      final gate = holdQueue();
      await shoot();
      await shoot();
      final deleting = provider.deleteReport(reportId);
      gate.complete();
      await deleting;

      expect(await dao.getReport(reportId), isNull);
      expect(provider.pendingCount(reportId), 0);
      expect(media.deletedReports, [reportId]);
    });
  });

  group('linked shots', () {
    var tempSeq = 0;

    Future<CaptureOutcome> shootLinked(
      String areaId,
      InspectionPhotoLink link,
    ) => provider.addShot(
      reportId: reportId,
      areaId: areaId,
      tempPath: '/cache/LINK_${++tempSeq}.jpg',
      capturedAt: DateTime.now(),
      link: link,
    );

    Future<InspectionItem> item(String areaType, String slug) async {
      final a = await area(areaType);
      return (await dao.getItems(
        reportId,
      )).singleWhere((i) => i.areaId == a.id && i.itemSlug == slug);
    }

    test('item and shot photos are saved with their link', () async {
      final cocina = await area('cocina');
      final meson = await item('cocina', 'meson');

      expect(
        await shootLinked(cocina.id, InspectionPhotoLink.item(meson.id)),
        CaptureOutcome.queued,
      );
      expect(
        await shootLinked(
          cocina.id,
          const InspectionPhotoLink.shot(InspectionShotSlot.panoDoor),
        ),
        CaptureOutcome.queued,
      );
      await provider.waitUntilSaved(reportId);

      final snapshot = (await dao.getSnapshot(reportId))!;
      expect(snapshot.photosOfItem(meson.id).single.label, 'cocina_1');
      expect(
        snapshot.shotPhoto(cocina.id, InspectionShotSlot.panoDoor)!.label,
        'cocina_2',
      );
      expect(snapshot.freePhotosOf(cocina.id), isEmpty);
    });

    test('pending counts per item and shot', () async {
      final cocina = await area('cocina');
      final meson = await item('cocina', 'meson');
      final gate = holdQueue();
      await shoot(areaId: cocina.id); // Libre: se está guardando.
      await shootLinked(cocina.id, InspectionPhotoLink.item(meson.id));
      await shootLinked(cocina.id, InspectionPhotoLink.item(meson.id));
      await shootLinked(
        cocina.id,
        const InspectionPhotoLink.shot(InspectionShotSlot.panoOpposite),
      );

      expect(provider.pendingCountForArea(cocina.id), 4);
      expect(provider.pendingFreeCountForArea(cocina.id), 1);
      expect(provider.pendingCountForItem(meson.id), 2);
      expect(
        provider.isShotPending(cocina.id, InspectionShotSlot.panoOpposite),
        isTrue,
      );
      expect(
        provider.isShotPending(cocina.id, InspectionShotSlot.panoDoor),
        isFalse,
      );
      gate.complete();
      await provider.waitUntilSaved(reportId);
      expect(provider.pendingCountForItem(meson.id), 0);
    });

    test('a taken or queued shot refuses another photo', () async {
      final sala = await area('sala');
      const door = InspectionPhotoLink.shot(InspectionShotSlot.panoDoor);
      final gate = holdQueue();
      expect(await shootLinked(sala.id, door), CaptureOutcome.queued);
      expect(await shootLinked(sala.id, door), CaptureOutcome.shotTaken);
      gate.complete();
      await provider.waitUntilSaved(reportId);
      expect(await shootLinked(sala.id, door), CaptureOutcome.shotTaken);
      expect(media.discardedTemps, hasLength(2));
      expect(await dao.countPhotos(reportId), 1);
    });

    test('a shot filled meanwhile is kept as a free photo', () async {
      final sala = await area('sala');
      // Dos fotos de la misma toma que quedaron en disco (cierre forzado).
      for (final id in ['old1', 'old2']) {
        media.addPending(
          PendingShot(
            mediaId: id,
            reportId: reportId,
            areaId: sala.id,
            capturedAt: DateTime.utc(2026, 12, 9),
            tzOffsetMinutes: -300,
            path: '/docs/inspections/$reportId/incoming/$id.jpg',
            link: const InspectionPhotoLink.shot(InspectionShotSlot.panoDoor),
          ),
        );
      }
      final errors = <String>[];
      final sub = provider.captureErrors.listen(errors.add);
      await provider.resumePending(reportId);
      await provider.waitUntilSaved(reportId);
      await Future<void>.delayed(Duration.zero);

      final snapshot = (await dao.getSnapshot(reportId))!;
      expect(
        snapshot.shotPhoto(sala.id, InspectionShotSlot.panoDoor)!.media.id,
        'old1',
      );
      expect(
        [for (final p in snapshot.freePhotosOf(sala.id)) p.media.id],
        ['old2'],
      );
      expect(errors, isEmpty);
      await sub.cancel();
    });

    test('a photo of an item whose section was deleted is dropped', () async {
      final room = await provider.addArea(
        reportId,
        InspectionAreaCatalog.find('habitacion')!,
      );
      final closet = (await dao.getItems(
        reportId,
      )).singleWhere((i) => i.areaId == room && i.itemSlug == 'closet');
      final gate = holdQueue();
      await shoot(); // Cocina: se está guardando.
      await shootLinked(room, InspectionPhotoLink.item(closet.id));
      await provider.deleteArea(room);
      gate.complete();
      await provider.waitUntilSaved(reportId);
      // media1 se guardó (y se limpió su pendiente); media2 se descartó.
      expect(await dao.countPhotos(reportId), 1);
      expect(media.discardedPending, ['media2', 'media1']);
      expect(media.processed, ['media1']);
    });
  });

  group('resume after the app was closed', () {
    PendingShot leftover(String mediaId, String areaId) => PendingShot(
      mediaId: mediaId,
      reportId: reportId,
      areaId: areaId,
      capturedAt: DateTime.utc(2026, 12, 9, 15),
      tzOffsetMinutes: -300,
      path: '/docs/inspections/$reportId/incoming/$mediaId.jpg',
    );

    test('pending shots on disk are saved', () async {
      final bano = await area('bano');
      media.addPending(leftover('lost1', bano.id));
      media.addPending(leftover('lost2', bano.id));

      await provider.resumeAllPending();
      await provider.waitUntilSaved(reportId);

      final photos = await dao.getPhotos(reportId);
      expect([for (final p in photos) p.media.id], ['lost1', 'lost2']);
      expect([for (final p in photos) p.label], ['bano_1', 'bano_2']);
      expect(photos.first.media.tzOffsetMinutes, -300);
      expect(media.pending[reportId], isEmpty);
    });

    test('a shot already stored is only cleaned up', () async {
      final sala = await area('sala');
      await provider.addShot(
        reportId: reportId,
        areaId: sala.id,
        tempPath: '/cache/a.jpg',
        capturedAt: DateTime.now(),
      );
      await provider.waitUntilSaved(reportId);
      // La app se cerró después de insertar pero antes de borrar el
      // pendiente.
      media.processed.clear();
      media.addPending(leftover('media1', sala.id));

      await provider.resumePending(reportId);
      await provider.waitUntilSaved(reportId);

      expect(media.processed, isEmpty);
      expect(await dao.countPhotos(reportId), 1);
      expect(media.pending[reportId], isEmpty);
    });

    test('the same shot is never queued twice', () async {
      final gate = holdQueue();
      final cocina = await area('cocina');
      media.addPending(leftover('lost1', cocina.id));
      await provider.resumePending(reportId);
      await provider.resumePending(reportId);
      expect(provider.pendingCount(reportId), 1);
      gate.complete();
      await provider.waitUntilSaved(reportId);
      expect(await dao.countPhotos(reportId), 1);
    });

    test('files with a pending original are not damaged', () async {
      final cocina = await area('cocina');
      media.addPending(leftover('half', cocina.id));
      media.filesOnDisk = [
        'inspections/$reportId/half.jpg',
        'inspections/$reportId/lost.jpg',
      ];
      expect(await provider.findOrphanFiles(reportId), [
        'inspections/$reportId/lost.jpg',
      ]);
    });
  });

  group('free space', () {
    const mb = 1024 * 1024;

    test('starting an inventory needs 200 MB', () async {
      storage.free = 199 * mb;
      expect(await provider.hasSpaceToStart(), isFalse);
      storage.free = 200 * mb;
      expect(await provider.hasSpaceToStart(), isTrue);
    });

    test('each photo needs 30 MB', () async {
      storage.free = 29 * mb;
      expect(await provider.hasSpaceForPhoto(), isFalse);
      storage.free = 30 * mb;
      expect(await provider.hasSpaceForPhoto(), isTrue);
    });

    test('an unknown free space does not block', () async {
      storage.free = null;
      expect(await provider.hasSpaceToStart(), isTrue);
      expect(await provider.hasSpaceForPhoto(), isTrue);
    });
  });

  group('logout', () {
    test('deletes the advisor inventories, rows and folders', () async {
      await shoot();
      await provider.waitUntilSaved(reportId);
      final second = await provider.createReport(
        advisorId: 7,
        reportType: InspectionReportType.moveIn,
        property: const InspectionPropertySelection(label: 'Casa'),
      );
      final other = await provider.createReport(
        advisorId: 99,
        reportType: InspectionReportType.moveOut,
        property: const InspectionPropertySelection(label: 'De otro'),
      );
      media.reportDirs.addAll([second, other, 'ghost']);

      await provider.deleteAdvisorData(7);

      expect(await dao.getReport(reportId), isNull);
      expect(await dao.getReport(second), isNull);
      expect(await dao.getReport(other), isNotNull);
      expect(await dao.countPhotos(reportId), 0);
      // Las carpetas del asesor y la que no tiene inventario.
      expect(
        media.deletedReports,
        unorderedEquals([reportId, second, 'ghost']),
      );
      expect(media.reportDirs, {other});
    });

    test('stops the queue before deleting', () async {
      final gate = holdQueue();
      await shoot();
      await shoot();
      final deleting = provider.deleteAdvisorData(7);
      gate.complete();
      await deleting;

      expect(await dao.getReport(reportId), isNull);
      expect(provider.pendingCount(reportId), 0);
      expect(media.processed, ['media1'], reason: 'media2 never compressed');
    });
  });

  group('photos and sections', () {
    test('deletePhoto removes the row and then the file', () async {
      await shoot();
      await provider.waitUntilSaved(reportId);
      final mediaId = (await dao.getPhotos(reportId)).single.media.id;
      await provider.deletePhoto(mediaId);
      expect(await dao.countPhotos(reportId), 0);
      expect(media.deletedFiles, ['inspections/$reportId/$mediaId.jpg']);
    });

    test('deleteArea removes the rows and then every file', () async {
      final room = await provider.addArea(
        reportId,
        InspectionAreaCatalog.find('habitacion')!,
      );
      await shoot(areaId: room);
      await shoot(areaId: room);
      await shoot(); // Cocina: se queda.
      await provider.waitUntilSaved(reportId);

      await provider.deleteArea(room);

      expect(await dao.getArea(room), isNull);
      expect(await dao.countPhotos(reportId), 1);
      expect(
        media.deletedFiles,
        unorderedEquals([
          'inspections/$reportId/media1.jpg',
          'inspections/$reportId/media2.jpg',
        ]),
      );
    });

    test('a required area is not deleted and keeps its queue', () async {
      final gate = holdQueue();
      await shoot();
      await expectLater(
        provider.deleteArea((await area('cocina')).id),
        throwsA(isA<InspectionException>()),
      );
      expect(provider.pendingCount(reportId), 1);
      gate.complete();
      await provider.waitUntilSaved(reportId);
      expect(await dao.countPhotos(reportId), 1);
    });

    test('a blank name keeps the current one', () async {
      final room = await provider.addArea(
        reportId,
        InspectionAreaCatalog.find('habitacion')!,
      );
      await provider.renameArea(room, '   ');
      expect((await dao.getArea(room))!.displayName, 'Habitación');
      await provider.renameArea(room, 'Alcoba');
      expect((await dao.getArea(room))!.displayName, 'Alcoba');
    });

    test('complete fails listing what is missing', () async {
      await fillRequired();
      final pisos = (await dao.getItems(
        reportId,
      )).firstWhere((i) => i.itemSlug == 'pisos');
      await provider.setItemCondition(pisos.id, InspectionCondition.poor);
      try {
        await provider.complete(reportId);
        fail('should not complete');
      } on InspectionException catch (e) {
        expect(e.error, InspectionError.incomplete);
        expect(
          InspectionProvider.describe(e),
          'Falta para finalizar:\n'
          'Cocina: 1 daño sin nota, 1 daño sin foto.',
        );
      }
    });

    test('reopening deletes the signature files', () async {
      await fillRequired();
      await provider.complete(reportId);
      await signOff(dao, reportId, signed: true, photo: true);

      await provider.reopen(reportId);

      expect(media.deletedFiles, [
        'inspections/$reportId/signoff/sig-$reportId.jpg',
        'inspections/$reportId/signoff/pic-$reportId.jpg',
      ]);
      expect(await dao.getSignoff(reportId), isNull);
    });

    test('signoff files no signature uses are deleted', () async {
      await fillRequired();
      await provider.complete(reportId);
      await signOff(dao, reportId, signed: true);
      final dir = 'inspections/$reportId/signoff';
      media.signoffFilesOnDisk = [
        '$dir/sig-$reportId.jpg',
        '$dir/old.jpg',
        '$dir/unsaved.jpg',
      ];

      expect(await provider.cleanSignoffOrphans(reportId), 2);
      expect(media.deletedFiles, ['$dir/old.jpg', '$dir/unsaved.jpg']);
    });

    test('a signature being saved is not an orphan', () async {
      await fillRequired();
      await provider.complete(reportId);
      final gate = media.signatureGate = Completer<void>();
      final signing = provider.signReport(
        reportId,
        signer: testSigner,
        signaturePng: Uint8List(8),
        consentVersion: 1,
      );
      await pumpEventQueue();
      media.signoffFilesOnDisk = ['inspections/$reportId/signoff/new.jpg'];

      expect(await provider.cleanSignoffOrphans(reportId), 0);
      gate.complete();
      await signing;
      expect(media.deletedFiles, isEmpty);
      expect(await dao.getSignoff(reportId), isNotNull);
    });

    test('checklist, access and service changes reach the database', () async {
      final sala = await area('sala');
      final items = await dao.getItems(reportId);
      final pisos = items.firstWhere(
        (i) => i.areaId == sala.id && i.itemSlug == 'pisos',
      );
      await provider.setItemCondition(pisos.id, InspectionCondition.fair);
      await provider.saveItemNotes(pisos.id, 'Rayado');
      expect(await provider.markAllGood(sala.id), 6);
      await provider.setReportType(reportId, InspectionReportType.moveOut);
      await provider.saveContractNumber(reportId, 'c-77');
      await provider.setAccessCount(reportId, InspectionAccessField.keys, 2);
      await provider.saveAccessNotes(reportId, 'Buzón');
      await provider.setService(reportId, InspectionService.gas, true);

      final snapshot = (await provider.watchSnapshot(reportId).first)!;
      final saved = snapshot.items.firstWhere((i) => i.id == pisos.id);
      expect(saved.condition, 'fair');
      expect(saved.notes, 'Rayado');
      expect(
        snapshot.itemsOf(sala.id).where((i) => i.condition == 'good'),
        hasLength(6),
      );
      expect(snapshot.report.reportType, 'move_out');
      expect(snapshot.report.contractNumber, 'C-77');
      expect(snapshot.report.keysCount, 2);
      expect(snapshot.report.accessNotes, 'Buzón');
      expect(snapshot.hasService(InspectionService.gas), isTrue);
      expect(snapshot.hasService(InspectionService.water), isFalse);
    });

    test('autosave on a completed report is silently discarded', () async {
      await fillRequired();
      await provider.complete(reportId);
      await provider.saveGeneralNotes(reportId, 'late keystroke');
      expect((await dao.getReport(reportId))!.generalNotes, '');
      final sala = await area('sala');
      await provider.saveAreaNotes(sala.id, 'late keystroke');
      expect((await dao.getArea(sala.id))!.notes, '');
      final item = (await dao.getItems(reportId)).first;
      await provider.saveItemNotes(item.id, 'late keystroke');
      expect((await dao.getItems(reportId)).first.notes, '');
      await provider.saveAccessNotes(reportId, 'late keystroke');
      expect((await dao.getReport(reportId))!.accessNotes, '');
    });
  });
}
