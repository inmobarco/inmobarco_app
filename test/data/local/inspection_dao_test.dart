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

  /// Inventario como los de la etapa 1: una sola sección `general`.
  Future<String> legacyReport() async {
    final t = DateTime.utc(2026, 12, 1);
    await db
        .into(db.inspectionReports)
        .insert(
          InspectionReportsCompanion.insert(
            id: 'legacy',
            propertyLabel: 'Apto viejo',
            advisorId: 7,
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.inspectionAreas)
        .insert(
          InspectionAreasCompanion.insert(
            id: 'legacy-general',
            reportId: 'legacy',
            areaType: InspectionAreaCatalog.general.slug,
            displayName: InspectionAreaCatalog.general.name,
            position: 1,
            isRequired: const Value(true),
            createdAt: t,
            updatedAt: t,
          ),
        );
    return 'legacy';
  }

  Future<String> addPhoto(
    String reportId, {
    String? areaId,
    int? maxPhotos,
  }) async {
    final id = 'm${++mediaSeq}';
    final photo = NewInspectionPhoto(
      id: id,
      reportId: reportId,
      areaId: areaId,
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

  Future<InspectionArea> areaOf(
    String reportId,
    String type, [
    int n = 1,
  ]) async => (await dao.getAreas(
    reportId,
  )).singleWhere((a) => a.areaType == type && a.instanceNumber == n);

  /// Una foto en cada sección obligatoria, para poder finalizar.
  Future<void> fillRequired(String reportId) async {
    for (final area in await dao.getAreas(reportId)) {
      if (area.isRequired) await addPhoto(reportId, areaId: area.id);
    }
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
    test('creates a draft with Cocina, Baño and Sala, all required', () async {
      final id = await newReport();
      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.draft);
      expect(report.reportType, InspectionReportType.moveIn);
      expect(report.advisorId, 7);
      expect(report.syncedAt, isNull);
      expect(report.completedAt, isNull);
      expect(report.createdAt.isUtc, isTrue);

      final areas = await dao.getAreas(id);
      expect([for (final a in areas) a.areaType], ['cocina', 'bano', 'sala']);
      expect(
        [for (final a in areas) a.displayName],
        ['Cocina', 'Baño', 'Sala'],
      );
      expect([for (final a in areas) a.position], [1, 2, 3]);
      expect(areas.every((a) => a.isRequired && a.instanceNumber == 1), isTrue);
      expect(areas.any((a) => a.areaType == 'general'), isFalse);
    });

    test('is atomic: a failing area insert leaves no report behind', () async {
      // La primera sección del segundo inventario reusa el id de una del
      // primero: el insert de la sección falla después del del inventario.
      final ids = ['r1', 'a1', 'a2', 'a3', 'r2', 'a1'].iterator;
      final failing = InspectionDao(db, newId: () => (ids..moveNext()).current);
      await failing.createReport(advisorId: 7, propertyLabel: 'First');
      await expectLater(
        failing.createReport(advisorId: 7, propertyLabel: 'Second'),
        throwsA(isA<SqliteException>()),
      );
      final reports = await db.select(db.inspectionReports).get();
      expect(reports.map((r) => r.id), ['r1']);
      expect(await db.select(db.inspectionAreas).get(), hasLength(3));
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

  group('areas', () {
    test('adding two baños and two habitaciones numbers them', () async {
      final id = await newReport();
      await dao.addArea(id, 'bano');
      await dao.addArea(id, 'habitacion');
      await dao.addArea(id, 'habitacion');

      final areas = await dao.getAreas(id);
      expect(
        [for (final a in areas) a.displayName],
        ['Cocina', 'Baño', 'Sala', 'Baño 2', 'Habitación', 'Habitación 2'],
      );
      expect([for (final a in areas) a.position], [1, 2, 3, 4, 5, 6]);
      final added = areas.skip(3);
      expect(added.any((a) => a.isRequired), isFalse);

      await addPhoto(id, areaId: (await areaOf(id, 'bano', 2)).id);
      await addPhoto(id, areaId: (await areaOf(id, 'habitacion', 2)).id);
      await addPhoto(id, areaId: (await areaOf(id, 'habitacion', 2)).id);
      expect(await labels(id), ['bano2_1', 'habitacion2_1', 'habitacion2_2']);
    });

    test('a new instance takes the highest number + 1', () async {
      final id = await newReport();
      final second = await dao.addArea(id, 'bano');
      await dao.addArea(id, 'bano');
      await dao.deleteArea(second);
      await dao.addArea(id, 'bano');

      final banos = [
        for (final a in await dao.getAreas(id))
          if (a.areaType == 'bano') a.instanceNumber,
      ];
      expect(banos, [1, 3, 4]);
    });

    test('only catalog types can be added', () async {
      final id = await newReport();
      expect(() => dao.addArea(id, 'general'), throwsArgumentError);
      expect(() => dao.addArea(id, 'piscina'), throwsArgumentError);
    });

    test('renaming changes the name but not the labels', () async {
      final id = await newReport();
      final areaId = await dao.addArea(id, 'habitacion');
      await addPhoto(id, areaId: areaId);

      await dao.renameArea(areaId, '  Habitación principal ');
      final area = (await dao.getArea(areaId))!;
      expect(area.displayName, 'Habitación principal');
      expect(await labels(id), ['habitacion_1']);
      expect(() => dao.renameArea(areaId, '   '), throwsArgumentError);
    });

    test('saves area notes', () async {
      final id = await newReport();
      final kitchen = await areaOf(id, 'cocina');
      await dao.updateAreaNotes(kitchen.id, 'Estufa con una hornilla dañada');
      expect(
        (await dao.getArea(kitchen.id))!.notes,
        'Estufa con una hornilla dañada',
      );
    });

    test('deleting an optional area removes its photos', () async {
      final id = await newReport();
      final kitchen = await areaOf(id, 'cocina');
      await addPhoto(id, areaId: kitchen.id);
      final room = await dao.addArea(id, 'habitacion');
      final p1 = await addPhoto(id, areaId: room);
      final p2 = await addPhoto(id, areaId: room);

      final removed = await dao.deleteArea(room);
      expect([for (final m in removed) m.id], unorderedEquals([p1, p2]));
      expect(await dao.getArea(room), isNull);
      expect(await dao.countPhotos(id), 1);
    });

    test('required areas cannot be deleted', () async {
      final id = await newReport();
      final bano = await areaOf(id, 'bano');
      await expectLater(
        dao.deleteArea(bano.id),
        throwsInspection(InspectionError.requiredAreaLocked),
      );
      expect(await dao.getAreas(id), hasLength(3));
    });

    test('watchAreas lists areas even without photos', () async {
      final id = await newReport();
      await dao.addArea(id, 'balcon');
      final areas = await dao.watchAreas(id).first;
      expect(
        [for (final a in areas) a.areaType],
        ['cocina', 'bano', 'sala', 'balcon'],
      );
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
      expect(await labels(id), ['cocina_1', 'cocina_2', 'cocina_3']);
      expect(photos.first.media.label, isNull, reason: 'only saved on finish');
      expect(photos.first.media.uploadStatus, InspectionUploadStatus.local);
      expect(photos.first.media.kind, InspectionMediaKind.photo);
      expect(photos.first.media.capturedAt, DateTime.utc(2026, 12, 9, 14));
    });

    test('numbering is independent per area', () async {
      final id = await newReport();
      final sala = await areaOf(id, 'sala');
      final cocina = await areaOf(id, 'cocina');
      await addPhoto(id, areaId: sala.id);
      await addPhoto(id, areaId: cocina.id);
      await addPhoto(id, areaId: sala.id);
      // Ordenadas por sección y luego por posición.
      expect(await labels(id), ['cocina_1', 'sala_1', 'sala_2']);
    });

    test('rejects an area of another report', () async {
      final id = await newReport();
      final other = await newReport();
      final foreign = await areaOf(other, 'cocina');
      await expectLater(
        addPhoto(id, areaId: foreign.id),
        throwsInspection(InspectionError.notFound),
      );
    });

    test('deleting cocina_2 of 5 renumbers the rest', () async {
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
      expect(await labels(id), [
        'cocina_1',
        'cocina_2',
        'cocina_3',
        'cocina_4',
      ]);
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

    test('enforces the photo limit across all areas', () async {
      final id = await newReport();
      final areas = await dao.getAreas(id);
      for (var i = 0; i < InspectionConstants.maxPhotosPerReport; i++) {
        await addPhoto(id, areaId: areas[i % areas.length].id);
      }
      await expectLater(
        addPhoto(id, areaId: areas.last.id),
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

  group('movePhoto', () {
    test('recomputes the labels of both areas', () async {
      final id = await newReport();
      final cocina = await areaOf(id, 'cocina');
      final sala = await areaOf(id, 'sala');
      final k = [
        for (var i = 0; i < 3; i++) await addPhoto(id, areaId: cocina.id),
      ];
      final s1 = await addPhoto(id, areaId: sala.id);

      await dao.movePhoto(k[1], sala.id);

      final photos = await dao.getPhotos(id);
      final byId = {for (final p in photos) p.media.id: p};
      expect(byId[k[0]]!.label, 'cocina_1');
      expect(byId[k[2]]!.label, 'cocina_2');
      expect(byId[k[2]]!.media.position, 2);
      expect(byId[s1]!.label, 'sala_1');
      expect(byId[k[1]]!.label, 'sala_2');
      expect(byId[k[1]]!.area.id, sala.id);
      expect(byId[k[1]]!.media.position, 2);
    });

    test('moving to the same area changes nothing', () async {
      final id = await newReport();
      final cocina = await areaOf(id, 'cocina');
      final a = await addPhoto(id, areaId: cocina.id);
      await addPhoto(id, areaId: cocina.id);
      await dao.movePhoto(a, cocina.id);
      final photos = await dao.getPhotos(id);
      expect([for (final p in photos) p.media.id].first, a);
      expect([for (final p in photos) p.media.position], [1, 2]);
    });

    test('rejects an area of another report', () async {
      final id = await newReport();
      final other = await newReport();
      final mediaId = await addPhoto(id);
      await expectLater(
        dao.movePhoto(mediaId, (await areaOf(other, 'sala')).id),
        throwsInspection(InspectionError.notFound),
      );
    });
  });

  group('complete / reopen', () {
    test('names every required area without photos', () async {
      final id = await newReport();
      await addPhoto(id, areaId: (await areaOf(id, 'cocina')).id);
      await dao.addArea(id, 'habitacion'); // Opcional y vacía: no cuenta.
      await expectLater(
        dao.completeReport(id),
        throwsA(
          isA<InspectionException>()
              .having(
                (e) => e.error,
                'error',
                InspectionError.requiredAreaEmpty,
              )
              .having((e) => e.areaNames, 'areaNames', ['Baño', 'Sala']),
        ),
      );
      expect((await dao.getReport(id))!.status, InspectionStatus.draft);
    });

    test('requires a property', () async {
      final id = await newReport(label: '  ');
      await fillRequired(id);
      await expectLater(
        dao.completeReport(id),
        throwsInspection(InspectionError.missingProperty),
      );
    });

    test('saves labels, status and completed_at', () async {
      final id = await newReport();
      await fillRequired(id);
      await addPhoto(id, areaId: (await areaOf(id, 'bano')).id);
      final room = await dao.addArea(id, 'habitacion');
      await dao.addArea(id, 'habitacion'); // Vacía: no impide finalizar.
      await addPhoto(id, areaId: room);
      await dao.completeReport(id);

      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.completed);
      expect(report.completedAt, isNotNull);
      final photos = await dao.getPhotos(id);
      expect(
        [for (final p in photos) p.media.label],
        ['cocina_1', 'bano_1', 'bano_2', 'sala_1', 'habitacion_1'],
      );
    });

    test('a completed report is read-only', () async {
      final id = await newReport();
      await fillRequired(id);
      final mediaId = (await dao.getPhotos(id)).first.media.id;
      final room = await dao.addArea(id, 'habitacion');
      final sala = await areaOf(id, 'sala');
      await dao.completeReport(id);

      final notDraft = throwsInspection(InspectionError.notDraft);
      await expectLater(addPhoto(id), notDraft);
      await expectLater(dao.deletePhoto(mediaId), notDraft);
      await expectLater(dao.movePhoto(mediaId, sala.id), notDraft);
      await expectLater(dao.updateCaption(mediaId, 'x'), notDraft);
      await expectLater(dao.updateGeneralNotes(id, 'x'), notDraft);
      await expectLater(dao.updateUnitLabel(id, 'x'), notDraft);
      await expectLater(dao.updateProperty(id, propertyLabel: 'x'), notDraft);
      await expectLater(dao.addArea(id, 'balcon'), notDraft);
      await expectLater(dao.renameArea(room, 'x'), notDraft);
      await expectLater(dao.updateAreaNotes(room, 'x'), notDraft);
      await expectLater(dao.deleteArea(room), notDraft);
      await expectLater(dao.completeReport(id), notDraft);
    });

    test('reopen goes back to draft and clears the saved labels', () async {
      final id = await newReport();
      await fillRequired(id);
      await dao.completeReport(id);
      await dao.reopenReport(id);

      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.draft);
      expect(report.completedAt, isNull);
      final photos = await dao.getPhotos(id);
      expect(photos.every((p) => p.media.label == null), isTrue);
      expect(await labels(id), ['cocina_1', 'bano_1', 'sala_1']);

      await dao.updateGeneralNotes(id, 'Editable otra vez');
      expect((await dao.getReport(id))!.generalNotes, 'Editable otra vez');
    });

    test('reopen is refused for drafts and synced reports', () async {
      final id = await newReport();
      await fillRequired(id);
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

  group('stage 1 reports', () {
    test('keep their General area and foto_N labels', () async {
      final id = await legacyReport();
      final areas = await dao.getAreas(id);
      expect(areas.single.displayName, 'General');

      await addPhoto(id);
      await addPhoto(id);
      expect(await labels(id), ['foto_1', 'foto_2']);
    });

    test('General is required and sections can be added', () async {
      final id = await legacyReport();
      final room = await dao.addArea(id, 'habitacion');
      await addPhoto(id, areaId: room);
      await expectLater(
        dao.completeReport(id),
        throwsA(
          isA<InspectionException>().having((e) => e.areaNames, 'areaNames', [
            'General',
          ]),
        ),
      );

      await addPhoto(id);
      await dao.completeReport(id);
      expect(await labels(id), ['foto_1', 'habitacion_1']);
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

    test('area changes bump the report updated_at', () async {
      final id = await newReport();
      final before = (await dao.getReport(id))!.updatedAt;
      await dao.updateAreaNotes((await areaOf(id, 'sala')).id, 'Piso rayado');
      expect((await dao.getReport(id))!.updatedAt.isAfter(before), isTrue);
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

  test('watchReports sums the size of the photos', () async {
    final id = await newReport();
    final empty = await newReport();
    await addPhoto(id);
    await addPhoto(id);
    final list = await dao.watchReports(7).first;
    final byId = {for (final s in list) s.report.id: s};
    expect(byId[id]!.sizeBytes, 1000000);
    expect(byId[empty]!.sizeBytes, 0);
  });

  test('mediaExists', () async {
    final id = await newReport();
    final mediaId = await addPhoto(id);
    expect(await dao.mediaExists(mediaId), isTrue);
    expect(await dao.mediaExists('nope'), isFalse);
  });

  test('deleteReportsOfAdvisor only deletes that advisor', () async {
    final a = await newReport();
    final b = await newReport();
    final other = await newReport(advisorId: 99);
    await addPhoto(a);
    await addPhoto(other);

    final deleted = await dao.deleteReportsOfAdvisor(7);

    expect(deleted, unorderedEquals([a, b]));
    expect(await dao.allReportIds(), {other});
    final media = await db.select(db.inspectionMediaItems).get();
    expect(media.map((m) => m.reportId).toSet(), {other});
    expect(await dao.deleteReportsOfAdvisor(7), isEmpty);
  });
}
