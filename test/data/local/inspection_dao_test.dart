import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';

import '../../helpers/inspection_fill.dart';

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

  Future<String> newReport({
    int advisorId = 7,
    String label = 'Apto 302',
    InspectionReportType type = InspectionReportType.moveIn,
  }) => dao.createReport(
    advisorId: advisorId,
    reportType: type,
    propertyLabel: label,
  );

  Future<String> addPhoto(
    String reportId, {
    String? areaId,
    String? itemId,
    String? meterId,
    InspectionShotSlot? shotSlot,
    int? maxPhotos,
  }) async {
    final id = 'm${++mediaSeq}';
    final photo = testPhoto(
      reportId,
      id,
      areaId: areaId,
      itemId: itemId,
      meterId: meterId,
      shotSlot: shotSlot,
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

  Future<InspectionItem> itemOf(
    String reportId,
    String areaType,
    String slug,
  ) async {
    final area = await areaOf(reportId, areaType);
    return (await dao.getItems(
      reportId,
    )).singleWhere((i) => i.areaId == area.id && i.itemSlug == slug);
  }

  Future<InspectionMeter> meterOf(
    String reportId,
    InspectionMeterService service,
  ) async => (await dao.getMeters(
    reportId,
  )).singleWhere((m) => m.service == service.value);

  Future<InspectionValidation> validate(String reportId) async =>
      (await dao.getSnapshot(reportId))!.validate();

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
    test('creates General, Cocina, Baño and Sala, all required', () async {
      final id = await newReport();
      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.draft);
      expect(report.reportType, InspectionReportType.moveIn.value);
      expect(report.checklistVersion, kChecklistVersion);
      expect(report.advisorId, 7);
      expect(report.keysCount, isNull);
      expect(report.syncedAt, isNull);
      expect(report.completedAt, isNull);
      expect(report.createdAt.isUtc, isTrue);

      final areas = await dao.getAreas(id);
      expect(
        [for (final a in areas) a.areaType],
        ['general', 'cocina', 'bano', 'sala'],
      );
      expect(
        [for (final a in areas) a.displayName],
        ['General', 'Cocina', 'Baño', 'Sala'],
      );
      expect([for (final a in areas) a.position], [1, 2, 3, 4]);
      expect(areas.every((a) => a.isRequired && a.instanceNumber == 1), isTrue);
    });

    test('saves the chosen report type', () async {
      final id = await newReport(type: InspectionReportType.moveOut);
      expect((await dao.getReport(id))!.reportType, 'move_out');
    });

    test('creates the catalog items unchecked and the three meters', () async {
      final id = await newReport();
      final snapshot = (await dao.getSnapshot(id))!;
      for (final area in snapshot.areas) {
        final items = snapshot.itemsOf(area.id);
        expect(
          [for (final i in items) i.itemSlug],
          [for (final c in InspectionChecklist.itemsFor(area.areaType)) c.slug],
          reason: area.areaType,
        );
        expect([for (final i in items) i.position].first, 1);
        expect(
          items.every((i) => i.condition == null && i.notes == ''),
          isTrue,
        );
      }
      expect(snapshot.items, hasLength(2 + 10 + 11 + 7));
      expect(
        [for (final m in snapshot.meters) m.service],
        ['energy', 'water', 'gas'],
      );
      expect(
        snapshot.meters.every((m) => m.reading == null && !m.notPresent),
        isTrue,
      );
    });

    test('is atomic: a failing insert leaves no report behind', () async {
      // El primer inventario usa 38 ids (1 + 4 secciones + 30 elementos + 3
      // contadores). La primera sección del segundo reusa el id de la
      // primera del primero: falla después del insert del inventario.
      var n = 0;
      final failing = InspectionDao(
        db,
        newId: () {
          n++;
          return n == 40 ? 'id2' : 'id$n';
        },
      );
      await failing.createReport(
        advisorId: 7,
        reportType: InspectionReportType.moveIn,
        propertyLabel: 'First',
      );
      await expectLater(
        failing.createReport(
          advisorId: 7,
          reportType: InspectionReportType.moveIn,
          propertyLabel: 'Second',
        ),
        throwsA(isA<SqliteException>()),
      );
      final reports = await db.select(db.inspectionReports).get();
      expect(reports.map((r) => r.id), ['id1']);
      expect(await db.select(db.inspectionAreas).get(), hasLength(4));
      expect(await db.select(db.inspectionItems).get(), hasLength(30));
      expect(await db.select(db.inspectionMeters).get(), hasLength(3));
    });
  });

  group('ensureChecklist', () {
    /// Borrador hecho antes del checklist: solo Cocina, sin elementos.
    Future<String> preChecklistReport({String status = 'draft'}) async {
      final t = DateTime.utc(2026, 12, 1);
      await db
          .into(db.inspectionReports)
          .insert(
            InspectionReportsCompanion.insert(
              id: 'old',
              status: Value(status),
              propertyLabel: 'Apto viejo',
              advisorId: 7,
              checklistVersion: const Value(0),
              createdAt: t,
              updatedAt: t,
            ),
          );
      await db
          .into(db.inspectionAreas)
          .insert(
            InspectionAreasCompanion.insert(
              id: 'old-cocina',
              reportId: 'old',
              areaType: 'cocina',
              displayName: 'Cocina',
              position: 1,
              isRequired: const Value(true),
              createdAt: t,
              updatedAt: t,
            ),
          );
      return 'old';
    }

    test('adds General first, the items and the meters', () async {
      final id = await preChecklistReport();
      await addPhoto(id, areaId: 'old-cocina');

      await dao.ensureChecklist(id);

      final snapshot = (await dao.getSnapshot(id))!;
      expect(snapshot.report.checklistVersion, kChecklistVersion);
      expect(
        [for (final a in snapshot.areas) a.areaType],
        ['general', 'cocina'],
      );
      expect(snapshot.generalArea!.isRequired, isTrue);
      expect(snapshot.itemsOf('old-cocina'), hasLength(10));
      expect(snapshot.itemsOf(snapshot.generalArea!.id), hasLength(2));
      expect(snapshot.meters, hasLength(3));
      expect(await labels(id), ['cocina_1'], reason: 'photos untouched');
    });

    test('is idempotent and keeps what exists', () async {
      final id = await newReport();
      final puerta = await itemOf(id, 'cocina', 'puerta');
      await dao.setItemCondition(puerta.id, InspectionCondition.poor);
      await dao.ensureChecklist(id);
      await dao.ensureChecklist(id);

      final snapshot = (await dao.getSnapshot(id))!;
      expect(snapshot.areas, hasLength(4));
      expect(snapshot.items, hasLength(30));
      expect(snapshot.meters, hasLength(3));
      expect((await itemOf(id, 'cocina', 'puerta')).condition, 'poor');
    });

    test('does nothing to a completed report', () async {
      final id = await preChecklistReport(status: 'completed');
      await dao.ensureChecklist(id);
      expect(await dao.getAreas(id), hasLength(1));
      expect(await dao.getItems(id), isEmpty);
      expect((await dao.getReport(id))!.checklistVersion, 0);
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
        [
          'General',
          'Cocina',
          'Baño',
          'Sala',
          'Baño 2',
          'Habitación',
          'Habitación 2',
        ],
      );
      expect([for (final a in areas) a.position], [1, 2, 3, 4, 5, 6, 7]);
      final added = areas.skip(4);
      expect(added.any((a) => a.isRequired), isFalse);

      await addPhoto(id, areaId: (await areaOf(id, 'bano', 2)).id);
      await addPhoto(id, areaId: (await areaOf(id, 'habitacion', 2)).id);
      await addPhoto(id, areaId: (await areaOf(id, 'habitacion', 2)).id);
      expect(await labels(id), ['bano2_1', 'habitacion2_1', 'habitacion2_2']);
    });

    test('a new area gets its catalog items', () async {
      final id = await newReport();
      final balcon = await dao.addArea(id, 'balcon');
      final items = (await dao.getSnapshot(id))!.itemsOf(balcon);
      expect(
        [for (final i in items) i.itemSlug],
        ['puerta', 'pisos', 'paredes', 'electrico', 'baranda', 'desague'],
      );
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

    test('a report holds up to 50 areas', () async {
      final id = await newReport();
      for (var i = 4; i < InspectionLimits.maxAreasPerReport; i++) {
        await dao.addArea(id, 'util');
      }
      await expectLater(
        dao.addArea(id, 'util'),
        throwsInspection(InspectionError.areaLimit),
      );
      expect(await dao.getAreas(id), hasLength(50));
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

    test('deleting an optional area removes its items and photos', () async {
      final id = await newReport();
      final kitchen = await areaOf(id, 'cocina');
      await addPhoto(id, areaId: kitchen.id);
      final room = await dao.addArea(id, 'habitacion');
      final closet = (await dao.getSnapshot(
        id,
      ))!.itemsOf(room).singleWhere((i) => i.itemSlug == 'closet');
      final p1 = await addPhoto(id, areaId: room);
      final p2 = await addPhoto(id, itemId: closet.id);
      final p3 = await addPhoto(
        id,
        areaId: room,
        shotSlot: InspectionShotSlot.panoDoor,
      );

      final removed = await dao.deleteArea(room);
      expect([for (final m in removed) m.id], unorderedEquals([p1, p2, p3]));
      expect(await dao.getArea(room), isNull);
      expect(await dao.countPhotos(id), 1);
      expect((await dao.getItems(id)).where((i) => i.areaId == room), isEmpty);
      expect(await dao.getItems(id), hasLength(30));
    });

    test('required areas cannot be deleted', () async {
      final id = await newReport();
      for (final type in ['general', 'bano']) {
        await expectLater(
          dao.deleteArea((await areaOf(id, type)).id),
          throwsInspection(InspectionError.requiredAreaLocked),
        );
      }
      expect(await dao.getAreas(id), hasLength(4));
    });

    test('watchAreas lists areas even without photos', () async {
      final id = await newReport();
      await dao.addArea(id, 'balcon');
      final areas = await dao.watchAreas(id).first;
      expect(
        [for (final a in areas) a.areaType],
        ['general', 'cocina', 'bano', 'sala', 'balcon'],
      );
    });
  });

  group('photos', () {
    test('without an area they go to General, labelled foto_N', () async {
      final id = await newReport();
      await addPhoto(id);
      await addPhoto(id);
      await addPhoto(id);

      final photos = await dao.getPhotos(id);
      expect([for (final p in photos) p.media.position], [1, 2, 3]);
      expect(photos.every((p) => p.area.areaType == 'general'), isTrue);
      expect(await labels(id), ['foto_1', 'foto_2', 'foto_3']);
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

    test('deleting foto_2 of 5 renumbers the rest', () async {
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

  group('linked photos', () {
    test('an item photo goes to the item area', () async {
      final id = await newReport();
      final meson = await itemOf(id, 'cocina', 'meson');
      final mediaId = await addPhoto(id, itemId: meson.id);

      final photo = (await dao.getPhotos(id)).single;
      expect(photo.media.id, mediaId);
      expect(photo.media.itemId, meson.id);
      expect(photo.area.areaType, 'cocina');
      expect(photo.label, 'cocina_1');
    });

    test('an item photo cannot name another area', () async {
      final id = await newReport();
      final meson = await itemOf(id, 'cocina', 'meson');
      await expectLater(
        addPhoto(id, itemId: meson.id, areaId: (await areaOf(id, 'sala')).id),
        throwsInspection(InspectionError.notFound),
      );
    });

    test('a meter photo goes to General', () async {
      final id = await newReport();
      final water = await meterOf(id, InspectionMeterService.water);
      await addPhoto(id, meterId: water.id);
      final photo = (await dao.getPhotos(id)).single;
      expect(photo.area.areaType, 'general');
      expect(photo.media.meterId, water.id);
      expect(photo.label, 'foto_1');
      await expectLater(
        addPhoto(id, meterId: water.id, areaId: 'not-general'),
        throwsArgumentError,
      );
    });

    test('items and meters of another report are refused', () async {
      final id = await newReport();
      final other = await newReport();
      await expectLater(
        addPhoto(id, itemId: (await itemOf(other, 'sala', 'pisos')).id),
        throwsInspection(InspectionError.notFound),
      );
      await expectLater(
        addPhoto(
          id,
          meterId: (await meterOf(other, InspectionMeterService.gas)).id,
        ),
        throwsInspection(InspectionError.notFound),
      );
      await expectLater(
        addPhoto(id, itemId: 'gone'),
        throwsInspection(InspectionError.notFound),
      );
    });

    test('a photo links to one thing at most', () async {
      final id = await newReport();
      final meson = await itemOf(id, 'cocina', 'meson');
      final gas = await meterOf(id, InspectionMeterService.gas);
      expect(
        () => addPhoto(id, itemId: meson.id, meterId: gas.id),
        throwsArgumentError,
      );
      expect(
        () => addPhoto(
          id,
          itemId: meson.id,
          shotSlot: InspectionShotSlot.panoDoor,
        ),
        throwsArgumentError,
      );
      // La base también lo impide.
      final mediaId = await addPhoto(id, itemId: meson.id);
      await expectLater(
        (db.update(db.inspectionMediaItems)..where((m) => m.id.equals(mediaId)))
            .write(const InspectionMediaItemsCompanion(shotSlot: Value('x'))),
        throwsA(isA<SqliteException>()),
      );
    });

    test('guided shots: one per slot, only the slots of the area', () async {
      final id = await newReport();
      final cocina = await areaOf(id, 'cocina');
      await addPhoto(
        id,
        areaId: cocina.id,
        shotSlot: InspectionShotSlot.panoDoor,
      );
      await expectLater(
        addPhoto(id, areaId: cocina.id, shotSlot: InspectionShotSlot.panoDoor),
        throwsInspection(InspectionError.shotTaken),
      );
      await addPhoto(
        id,
        areaId: cocina.id,
        shotSlot: InspectionShotSlot.panoOpposite,
      );

      final general = await areaOf(id, 'general');
      await expectLater(
        addPhoto(id, areaId: general.id, shotSlot: InspectionShotSlot.panoDoor),
        throwsArgumentError,
      );
      final util = await dao.addArea(id, 'util');
      await addPhoto(id, areaId: util, shotSlot: InspectionShotSlot.panoDoor);
      await expectLater(
        addPhoto(id, areaId: util, shotSlot: InspectionShotSlot.panoOpposite),
        throwsArgumentError,
      );

      final snapshot = (await dao.getSnapshot(id))!;
      expect(
        snapshot.shotPhoto(cocina.id, InspectionShotSlot.panoDoor)!.label,
        'cocina_1',
      );
      expect(snapshot.freePhotosOf(cocina.id), isEmpty);
    });

    test('deleting a linked item or meter keeps the photo', () async {
      final id = await newReport();
      final meson = await itemOf(id, 'cocina', 'meson');
      final mediaId = await addPhoto(id, itemId: meson.id);
      await (db.delete(
        db.inspectionItems,
      )..where((i) => i.id.equals(meson.id))).go();
      final media = (await dao.getPhotos(id)).single.media;
      expect(media.id, mediaId);
      expect(media.itemId, isNull);
    });
  });

  group('checklist', () {
    test('sets and clears a condition', () async {
      final id = await newReport();
      final pisos = await itemOf(id, 'sala', 'pisos');
      await dao.setItemCondition(pisos.id, InspectionCondition.fair);
      expect((await itemOf(id, 'sala', 'pisos')).condition, 'fair');
      await dao.setItemCondition(pisos.id, null);
      expect((await itemOf(id, 'sala', 'pisos')).condition, isNull);
    });

    test('saves item notes', () async {
      final id = await newReport();
      final pisos = await itemOf(id, 'sala', 'pisos');
      await dao.updateItemNotes(pisos.id, 'Rayón junto a la ventana');
      expect(
        (await itemOf(id, 'sala', 'pisos')).notes,
        'Rayón junto a la ventana',
      );
    });

    test('"Todo en buen estado" only marks unchecked items', () async {
      final id = await newReport();
      final sala = await areaOf(id, 'sala');
      final pisos = await itemOf(id, 'sala', 'pisos');
      final techo = await itemOf(id, 'sala', 'techo');
      final ventanas = await itemOf(id, 'sala', 'ventanas');
      await dao.setItemCondition(pisos.id, InspectionCondition.fair);
      await dao.setItemCondition(techo.id, InspectionCondition.poor);
      await dao.setItemCondition(ventanas.id, InspectionCondition.na);

      expect(await dao.markAllGood(sala.id), 4);
      final items = (await dao.getSnapshot(id))!.itemsOf(sala.id);
      expect(
        {for (final i in items) i.itemSlug: i.condition},
        {
          'puerta': 'good',
          'pisos': 'fair',
          'paredes': 'good',
          'techo': 'poor',
          'ventanas': 'na',
          'electrico': 'good',
          'muebles_fijos': 'good',
        },
      );
      expect(await dao.markAllGood(sala.id), 0);
      // Las demás secciones no cambian.
      expect((await itemOf(id, 'cocina', 'pisos')).condition, isNull);
    });
  });

  group('report fields', () {
    test('type, contract number, access counts and notes', () async {
      final id = await newReport();
      await dao.setReportType(id, InspectionReportType.moveOut);
      await dao.updateContractNumber(id, '  ab-123 ');
      await dao.updateAccessCount(id, InspectionAccessField.keys, 3);
      await dao.updateAccessCount(id, InspectionAccessField.remotes, 0);
      await dao.updateAccessNotes(id, '2 de puerta, 1 de buzón');

      var report = (await dao.getReport(id))!;
      expect(report.reportType, 'move_out');
      expect(report.contractNumber, 'AB-123');
      expect(report.keysCount, 3);
      expect(report.remotesCount, 0);
      expect(report.cardsCount, isNull);
      expect(report.accessNotes, '2 de puerta, 1 de buzón');

      await dao.updateContractNumber(id, '  ');
      await dao.updateAccessCount(id, InspectionAccessField.keys, null);
      report = (await dao.getReport(id))!;
      expect(report.contractNumber, isNull);
      expect(report.keysCount, isNull);
    });

    test('access counts go from 0 to 99', () async {
      final id = await newReport();
      await dao.updateAccessCount(id, InspectionAccessField.cards, 99);
      expect(
        () => dao.updateAccessCount(id, InspectionAccessField.cards, 100),
        throwsArgumentError,
      );
      expect(
        () => dao.updateAccessCount(id, InspectionAccessField.cards, -1),
        throwsArgumentError,
      );
    });
  });

  group('meters', () {
    test('number and reading', () async {
      final id = await newReport();
      final energy = await meterOf(id, InspectionMeterService.energy);
      await dao.updateMeterNumber(energy.id, ' 123456 ');
      await dao.updateMeterReading(energy.id, 12345.125);
      var meter = await meterOf(id, InspectionMeterService.energy);
      expect(meter.meterNumber, '123456');
      expect(meter.reading, 12345.125);

      await dao.updateMeterNumber(energy.id, '');
      await dao.updateMeterReading(energy.id, null);
      meter = await meterOf(id, InspectionMeterService.energy);
      expect(meter.meterNumber, isNull);
      expect(meter.reading, isNull);
    });

    test('rejects readings the API would refuse', () async {
      final id = await newReport();
      final water = await meterOf(id, InspectionMeterService.water);
      for (final bad in [-1.0, 1.2345, 1e9, double.nan]) {
        expect(
          () => dao.updateMeterReading(water.id, bad),
          throwsArgumentError,
          reason: '$bad',
        );
      }
      await dao.updateMeterReading(water.id, 999999999.999);
      await dao.updateMeterReading(water.id, 0);
    });

    test(
      'only gas can be marked "No tiene", which clears the reading',
      () async {
        final id = await newReport();
        final gas = await meterOf(id, InspectionMeterService.gas);
        await dao.updateMeterReading(gas.id, 10);
        await dao.setMeterNotPresent(gas.id, true);
        var meter = await meterOf(id, InspectionMeterService.gas);
        expect(meter.notPresent, isTrue);
        expect(meter.reading, isNull);
        await dao.setMeterNotPresent(gas.id, false);
        meter = await meterOf(id, InspectionMeterService.gas);
        expect(meter.notPresent, isFalse);

        final energy = await meterOf(id, InspectionMeterService.energy);
        await expectLater(
          dao.setMeterNotPresent(energy.id, true),
          throwsArgumentError,
        );
        await dao.setMeterNotPresent(energy.id, false);
      },
    );
  });

  group('validation', () {
    test('a new report lists everything that is missing', () async {
      final id = await newReport();
      final validation = await validate(id);
      expect(validation.isComplete, isFalse);
      expect(validation.itemsReviewed, 0);
      expect(validation.itemsTotal, 30);

      final general = await areaOf(id, 'general');
      expect(validation.firstIncompleteAreaId, general.id);
      expect(validation.summary(), [
        'General: 2 elementos sin revisar, sin contar: llaves, controles '
            'remotos, tarjetas o tags, falta la lectura de energía, falta la '
            'foto del contador de energía, falta la lectura de agua, falta la '
            'foto del contador de agua, falta la lectura de gas, falta la '
            'foto del contador de gas.',
        'Cocina: faltan 2 tomas guiadas, 10 elementos sin revisar.',
        'Baño: faltan 2 tomas guiadas, 11 elementos sin revisar.',
        'Sala: faltan 2 tomas guiadas, 7 elementos sin revisar.',
      ]);
      final cocina = validation.progress[(await areaOf(id, 'cocina')).id]!;
      expect(cocina.itemsTotal, 10);
      expect(cocina.shotsTotal, 2);
      expect(cocina.isComplete, isFalse);
    });

    test('a filled report is complete', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      final validation = await validate(id);
      expect(validation.issues, isEmpty);
      expect(validation.summary(), isEmpty);
      expect(validation.firstIncompleteAreaId, isNull);
      expect(validation.itemsReviewed, 30);
    });

    test('Regular or Malo needs a note and a linked photo', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      final meson = await itemOf(id, 'cocina', 'meson');
      await dao.setItemCondition(meson.id, InspectionCondition.fair);

      var validation = await validate(id);
      expect(
        [for (final i in validation.issues) i.kind],
        [
          InspectionIssueKind.itemNoteMissing,
          InspectionIssueKind.itemPhotoMissing,
        ],
      );
      expect(validation.issues.first.itemId, meson.id);
      expect(validation.summary(), [
        'Cocina: 1 daño sin nota, 1 daño sin foto.',
      ]);
      final cocina = (await areaOf(id, 'cocina')).id;
      expect(validation.firstIncompleteAreaId, cocina);
      expect(validation.progress[cocina]!.defects, 1);

      await dao.updateItemNotes(meson.id, ' abc ');
      validation = await validate(id);
      expect(
        validation.issues.map((i) => i.kind),
        contains(InspectionIssueKind.itemNoteMissing),
        reason: 'needs 5 characters without the outer spaces',
      );

      await dao.updateItemNotes(meson.id, 'Mancha de grasa');
      final photo = await addPhoto(id, itemId: meson.id);
      expect((await validate(id)).isComplete, isTrue);

      // Borrar la única foto lo deja incompleto otra vez.
      await dao.deletePhoto(photo);
      expect(
        [for (final i in (await validate(id)).issues) i.kind],
        [InspectionIssueKind.itemPhotoMissing],
      );
    });

    test('gas present needs reading and photo', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      final gas = await meterOf(id, InspectionMeterService.gas);
      await dao.setMeterNotPresent(gas.id, false);
      expect((await validate(id)).summary(), [
        'General: falta la lectura de gas, falta la foto del contador de gas.',
      ]);
      await dao.updateMeterReading(gas.id, 0);
      await addPhoto(id, meterId: gas.id);
      expect((await validate(id)).isComplete, isTrue);
    });

    test('an empty optional area only needs its checklist and shots', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      await dao.addArea(id, 'util');
      expect((await validate(id)).summary(), [
        'Útil: falta 1 toma guiada, 3 elementos sin revisar.',
      ]);
    });

    test('the header comes first in the summary', () async {
      final id = await newReport(label: '  ');
      await fillChecklist(dao, id);
      final validation = await validate(id);
      expect(validation.summary(), ['Elige el inmueble.']);
      expect(validation.firstIncompleteAreaId, isNull);
    });
  });

  group('complete / reopen', () {
    test('refuses an incomplete report with the validation', () async {
      final id = await newReport();
      await expectLater(
        dao.completeReport(id),
        throwsA(
          isA<InspectionException>()
              .having((e) => e.error, 'error', InspectionError.incomplete)
              .having(
                (e) => e.validation?.isComplete,
                'validation.isComplete',
                false,
              ),
        ),
      );
      expect((await dao.getReport(id))!.status, InspectionStatus.draft);
    });

    test('saves labels, status and completed_at', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      final room = await dao.addArea(id, 'habitacion');
      await dao.markAllGood(room);
      for (final slot in InspectionShotSlot.values) {
        await addPhoto(id, areaId: room, shotSlot: slot);
      }
      await addPhoto(id, areaId: room);
      final draftLabels = await labels(id);
      await dao.completeReport(id);

      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.completed);
      expect(report.completedAt, isNotNull);
      final photos = await dao.getPhotos(id);
      expect([for (final p in photos) p.media.label], draftLabels);
      expect(
        [
          for (final p in photos) p.media.label,
        ].where((l) => l!.startsWith('habitacion')),
        ['habitacion_1', 'habitacion_2', 'habitacion_3'],
      );
    });

    test('a completed report is read-only', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      final mediaId = (await dao.getPhotos(id)).first.media.id;
      final room = await dao.addArea(id, 'habitacion');
      await dao.markAllGood(room);
      for (final slot in InspectionShotSlot.values) {
        await addPhoto(id, areaId: room, shotSlot: slot);
      }
      final item = await itemOf(id, 'sala', 'pisos');
      final meter = await meterOf(id, InspectionMeterService.energy);
      await dao.completeReport(id);

      final notDraft = throwsInspection(InspectionError.notDraft);
      await expectLater(addPhoto(id), notDraft);
      await expectLater(dao.deletePhoto(mediaId), notDraft);
      await expectLater(dao.updateCaption(mediaId, 'x'), notDraft);
      await expectLater(dao.updateGeneralNotes(id, 'x'), notDraft);
      await expectLater(dao.updateUnitLabel(id, 'x'), notDraft);
      await expectLater(dao.updateProperty(id, propertyLabel: 'x'), notDraft);
      await expectLater(
        dao.setReportType(id, InspectionReportType.moveOut),
        notDraft,
      );
      await expectLater(dao.updateContractNumber(id, 'x'), notDraft);
      await expectLater(
        dao.updateAccessCount(id, InspectionAccessField.keys, 1),
        notDraft,
      );
      await expectLater(dao.updateAccessNotes(id, 'x'), notDraft);
      await expectLater(dao.addArea(id, 'balcon'), notDraft);
      await expectLater(dao.renameArea(room, 'x'), notDraft);
      await expectLater(dao.updateAreaNotes(room, 'x'), notDraft);
      await expectLater(dao.deleteArea(room), notDraft);
      await expectLater(
        dao.setItemCondition(item.id, InspectionCondition.poor),
        notDraft,
      );
      await expectLater(dao.updateItemNotes(item.id, 'x'), notDraft);
      await expectLater(dao.markAllGood(room), notDraft);
      await expectLater(dao.updateMeterReading(meter.id, 1), notDraft);
      await expectLater(dao.updateMeterNumber(meter.id, '1'), notDraft);
      await expectLater(dao.completeReport(id), notDraft);
    });

    test('reopen goes back to draft and clears the saved labels', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
      final draftLabels = await labels(id);
      await dao.completeReport(id);
      await dao.reopenReport(id);

      final report = (await dao.getReport(id))!;
      expect(report.status, InspectionStatus.draft);
      expect(report.completedAt, isNull);
      final photos = await dao.getPhotos(id);
      expect(photos.every((p) => p.media.label == null), isTrue);
      expect(await labels(id), draftLabels);
      expect((await validate(id)).isComplete, isTrue);

      await dao.updateGeneralNotes(id, 'Editable otra vez');
      expect((await dao.getReport(id))!.generalNotes, 'Editable otra vez');
    });

    test('reopen is refused for drafts and synced reports', () async {
      final id = await newReport();
      await fillChecklist(dao, id);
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

    test('area, item and meter changes bump the report updated_at', () async {
      final id = await newReport();
      Future<DateTime> stamp() async => (await dao.getReport(id))!.updatedAt;

      var before = await stamp();
      await dao.updateAreaNotes((await areaOf(id, 'sala')).id, 'Piso rayado');
      expect((await stamp()).isAfter(before), isTrue);

      before = await stamp();
      final pisos = await itemOf(id, 'sala', 'pisos');
      await dao.setItemCondition(pisos.id, InspectionCondition.good);
      expect((await stamp()).isAfter(before), isTrue);

      before = await stamp();
      final water = await meterOf(id, InspectionMeterService.water);
      await dao.updateMeterReading(water.id, 3);
      expect((await stamp()).isAfter(before), isTrue);
    });
  });

  test('watchSnapshot emits on item changes', () async {
    final id = await newReport();
    final pisos = await itemOf(id, 'sala', 'pisos');
    final conditions = dao
        .watchSnapshot(id)
        .map((s) => s!.items.singleWhere((i) => i.id == pisos.id).condition);
    final expectation = expectLater(conditions, emitsThrough('poor'));
    await dao.setItemCondition(pisos.id, InspectionCondition.poor);
    await expectation;
  });

  test('deleteReport cascades to areas, items, meters and media', () async {
    final keep = await newReport();
    await addPhoto(keep);
    final id = await newReport();
    await addPhoto(id);
    await addPhoto(id, itemId: (await itemOf(id, 'sala', 'pisos')).id);

    await dao.deleteReport(id);

    expect(await dao.getReport(id), isNull);
    for (final rows in [
      await db.select(db.inspectionAreas).get(),
      await db.select(db.inspectionItems).get(),
      await db.select(db.inspectionMeters).get(),
      await db.select(db.inspectionMediaItems).get(),
    ]) {
      expect(rows.map((r) => (r as dynamic).reportId).toSet(), {keep});
    }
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
