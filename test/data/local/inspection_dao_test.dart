import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';

void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late DateTime now;
  var mediaSeq = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 9, 15);
    mediaSeq = 0;
    // Reloj que avanza un segundo por lectura: órdenes y fechas deterministas.
    dao = InspectionDao(
      db,
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
  });

  tearDown(() => db.close());

  Future<String> newReport({int advisorId = 7, String label = 'Apto 302'}) =>
      dao.createReport(advisorId: advisorId, propertyLabel: label);

  Future<String> addPhoto(String reportId, {int? maxPhotos}) async {
    final id = 'm${++mediaSeq}';
    final photo = NewInspectionPhoto(
      id: id,
      reportId: reportId,
      localPath: 'inspections/$reportId/$id.jpg',
      width: 2048,
      height: 1536,
      sizeBytes: 500000,
      sha256: 'a' * 64,
      capturedAt: DateTime.utc(2026, 12, 9, 14),
      tzOffsetMinutes: -300,
    );
    if (maxPhotos == null) {
      await dao.insertPhoto(photo);
    } else {
      await dao.insertPhoto(photo, maxPhotos: maxPhotos);
    }
    return id;
  }

  Future<List<String>> labels(String reportId) async => [
    for (final p in await dao.getPhotos(reportId)) p.label,
  ];

  Matcher throwsInspection(InspectionError error) => throwsA(
    isA<InspectionException>().having((e) => e.error, 'error', error),
  );

  test('foreign keys are enabled', () async {
    final result = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(result.data.values.single, 1);
  });

  group('createReport', () {
    test('creates a draft with a required general area', () async {
      final id = await newReport();
      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.draft);
      expect(report.reportType, InspectionReportType.moveIn);
      expect(report.advisorId, 7);
      expect(report.syncedAt, isNull);
      expect(report.completedAt, isNull);
      expect(report.createdAt.isUtc, isTrue);

      final areas = await dao.getAreas(id);
      expect(areas, hasLength(1));
      expect(areas.single.areaType, 'general');
      expect(areas.single.isRequired, isTrue);
      expect(areas.single.instanceNumber, 1);
    });

    test('is atomic: a failing area insert leaves no report behind', () async {
      // La sección del segundo inventario reusa el id de la del primero:
      // el insert de la sección falla después del insert del inventario.
      final ids = ['r1', 'area', 'r2', 'area'].iterator;
      final failing = InspectionDao(db, newId: () => (ids..moveNext()).current);
      await failing.createReport(advisorId: 7, propertyLabel: 'First');
      await expectLater(
        failing.createReport(advisorId: 7, propertyLabel: 'Second'),
        throwsA(isA<SqliteException>()),
      );
      final reports = await db.select(db.inspectionReports).get();
      expect(reports.map((r) => r.id), ['r1']);
    });
  });

  group('watchReports', () {
    test('filters by advisor, newest first, with photo counts', () async {
      final older = await newReport(label: 'A');
      final newer = await newReport(label: 'B');
      await newReport(advisorId: 99, label: 'Other advisor');
      await addPhoto(older);
      await addPhoto(older);

      final list = await dao.watchReports(7).first;
      expect([for (final s in list) s.report.id], [newer, older]);
      expect([for (final s in list) s.photoCount], [0, 2]);
      expect(await dao.watchReports(99).first, hasLength(1));
      expect(await dao.watchReports(1).first, isEmpty);
    });
  });

  group('photos', () {
    test('appends at max position + 1 and computes draft labels', () async {
      final id = await newReport();
      await addPhoto(id);
      await addPhoto(id);
      await addPhoto(id);

      final photos = await dao.getPhotos(id);
      expect([for (final p in photos) p.media.position], [1, 2, 3]);
      expect(await labels(id), ['foto_1', 'foto_2', 'foto_3']);
      expect(photos.first.media.label, isNull, reason: 'only saved on finish');
      expect(photos.first.media.uploadStatus, InspectionUploadStatus.local);
      expect(photos.first.media.kind, InspectionMediaKind.photo);
      expect(photos.first.media.capturedAt, DateTime.utc(2026, 12, 9, 14));
    });

    test('deleting foto_2 of 5 renumbers the rest to foto_1..foto_4', () async {
      final id = await newReport();
      final ids = [for (var i = 0; i < 5; i++) await addPhoto(id)];

      final deleted = await dao.deletePhoto(ids[1]);
      expect(deleted.localPath, 'inspections/$id/${ids[1]}.jpg');

      final photos = await dao.getPhotos(id);
      expect(
        [for (final p in photos) p.media.id],
        [ids[0], ids[2], ids[3], ids[4]],
      );
      expect([for (final p in photos) p.media.position], [1, 2, 3, 4]);
      expect(await labels(id), ['foto_1', 'foto_2', 'foto_3', 'foto_4']);
    });

    test('a new photo after a deletion takes the next free position', () async {
      final id = await newReport();
      final first = await addPhoto(id);
      await addPhoto(id);
      await dao.deletePhoto(first);
      await addPhoto(id);
      final photos = await dao.getPhotos(id);
      expect([for (final p in photos) p.media.position], [1, 2]);
    });

    test('enforces the photo limit', () async {
      final id = await newReport();
      for (var i = 0; i < InspectionConstants.maxPhotosPerReport; i++) {
        await addPhoto(id);
      }
      await expectLater(
        addPhoto(id),
        throwsInspection(InspectionError.photoLimit),
      );
      expect(await dao.countPhotos(id), InspectionConstants.maxPhotosPerReport);
    });

    test('updates the caption', () async {
      final id = await newReport();
      final mediaId = await addPhoto(id);
      await dao.updateCaption(mediaId, 'Grieta en el techo');
      expect(
        (await dao.getPhotos(id)).single.media.caption,
        'Grieta en el techo',
      );
    });
  });

  group('complete / reopen', () {
    test('requires at least one photo', () async {
      final id = await newReport();
      await expectLater(
        dao.completeReport(id),
        throwsInspection(InspectionError.noPhotos),
      );
    });

    test('requires a property', () async {
      final id = await newReport(label: '  ');
      await addPhoto(id);
      await expectLater(
        dao.completeReport(id),
        throwsInspection(InspectionError.missingProperty),
      );
    });

    test('saves labels, status and completed_at', () async {
      final id = await newReport();
      await addPhoto(id);
      await addPhoto(id);
      await dao.completeReport(id);

      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.completed);
      expect(report.completedAt, isNotNull);
      final photos = await dao.getPhotos(id);
      expect([for (final p in photos) p.media.label], ['foto_1', 'foto_2']);
    });

    test('a completed report is read-only', () async {
      final id = await newReport();
      final mediaId = await addPhoto(id);
      await dao.completeReport(id);

      final notDraft = throwsInspection(InspectionError.notDraft);
      await expectLater(addPhoto(id), notDraft);
      await expectLater(dao.deletePhoto(mediaId), notDraft);
      await expectLater(dao.updateCaption(mediaId, 'x'), notDraft);
      await expectLater(dao.updateGeneralNotes(id, 'x'), notDraft);
      await expectLater(dao.updateUnitLabel(id, 'x'), notDraft);
      await expectLater(dao.updateProperty(id, propertyLabel: 'x'), notDraft);
      await expectLater(dao.completeReport(id), notDraft);
    });

    test('reopen goes back to draft and clears the saved labels', () async {
      final id = await newReport();
      await addPhoto(id);
      await dao.completeReport(id);
      await dao.reopenReport(id);

      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.draft);
      expect(report.completedAt, isNull);
      final photo = (await dao.getPhotos(id)).single;
      expect(photo.media.label, isNull);
      expect(photo.label, 'foto_1');

      await dao.updateGeneralNotes(id, 'Editable otra vez');
      expect((await dao.getReport(id))!.generalNotes, 'Editable otra vez');
    });

    test('reopen is refused for drafts and synced reports', () async {
      final id = await newReport();
      await addPhoto(id);
      await expectLater(
        dao.reopenReport(id),
        throwsInspection(InspectionError.notCompleted),
      );

      await dao.completeReport(id);
      await (db.update(
        db.inspectionReports,
      )..where((r) => r.id.equals(id))).write(
        InspectionReportsCompanion(syncedAt: Value(DateTime.utc(2027))),
      );
      await expectLater(
        dao.reopenReport(id),
        throwsInspection(InspectionError.alreadySynced),
      );
      expect((await dao.getReport(id))!.status, InspectionStatus.completed);
    });
  });

  group('updates', () {
    test('property, unit and notes are saved and bump updated_at', () async {
      final id = await newReport();
      final before = (await dao.getReport(id))!.updatedAt;

      await dao.updateProperty(
        id,
        propertyLabel: 'Casa · Cra 1',
        propertyIdWasi: '123',
        propertyReference: 'AP-1',
      );
      await dao.updateUnitLabel(id, 'Torre 2');
      await dao.updateGeneralNotes(id, 'Todo en orden');

      final report = (await dao.getReport(id))!;
      expect(report.propertyLabel, 'Casa · Cra 1');
      expect(report.propertyIdWasi, '123');
      expect(report.propertyReference, 'AP-1');
      expect(report.unitLabel, 'Torre 2');
      expect(report.generalNotes, 'Todo en orden');
      expect(report.updatedAt.isAfter(before), isTrue);
    });
  });

  test('deleteReport cascades to areas and media', () async {
    final keep = await newReport();
    await addPhoto(keep);
    final id = await newReport();
    await addPhoto(id);
    await addPhoto(id);

    await dao.deleteReport(id);

    expect(await dao.getReport(id), isNull);
    final areas = await db.select(db.inspectionAreas).get();
    expect(areas.map((a) => a.reportId).toSet(), {keep});
    final media = await db.select(db.inspectionMediaItems).get();
    expect(media.map((m) => m.reportId).toSet(), {keep});
  });

  test('dates round-trip as UTC', () async {
    final id = await newReport();
    await addPhoto(id);
    final photo = (await dao.getPhotos(id)).single.media;
    expect(photo.capturedAt.isUtc, isTrue);
    expect(photo.tzOffsetMinutes, -300);
    expect(photo.createdAt.isUtc, isTrue);
  });
}
