import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/data/local/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

/// Pruebas de migración contra los esquemas guardados en `drift_schemas/`.
///
/// Al subir `schemaVersion`:
/// 1. `dart run drift_dev make-migrations` guarda el nuevo esquema y
///    regenera `generated/`.
/// 2. Escribir el paso en `AppDatabase.migration` (`stepByStep`).
/// 3. Agregar aquí una prueba `vN → vN+1` que verifique también los datos.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('the current schema is the last saved one', () async {
    final latest = GeneratedHelper.versions.last;
    final schema = await verifier.schemaAt(latest);
    final db = AppDatabase(schema.newConnection());
    expect(db.schemaVersion, latest);
    await verifier.migrateAndValidate(db, latest);
    await db.close();
  });

  test('every saved version upgrades to the current schema', () async {
    for (final from in GeneratedHelper.versions) {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, db.schemaVersion);
      await db.close();
    }
  });

  test('v1 → v2 keeps reports, areas and photos', () async {
    const stamp = '2026-12-01T15:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, db) {
        batch.insert(
          db.inspectionReports,
          v1.InspectionReportsCompanion.insert(
            id: 'r1',
            propertyLabel: 'Apto 101',
            advisorId: 7,
            createdAt: stamp,
            updatedAt: stamp,
          ),
        );
        batch.insert(
          db.inspectionReports,
          v1.InspectionReportsCompanion.insert(
            id: 'r2',
            status: const Value('completed'),
            propertyLabel: 'Casa 5',
            advisorId: 7,
            createdAt: stamp,
            updatedAt: stamp,
            completedAt: const Value(stamp),
          ),
        );
        batch.insert(
          db.inspectionAreas,
          v1.InspectionAreasCompanion.insert(
            id: 'a1',
            reportId: 'r1',
            areaType: 'cocina',
            displayName: 'Cocina',
            position: 1,
            createdAt: stamp,
            updatedAt: stamp,
          ),
        );
        batch.insert(
          db.inspectionMedia,
          v1.InspectionMediaCompanion.insert(
            id: 'm1',
            reportId: 'r1',
            areaId: 'a1',
            localPath: 'inspections/r1/m1.jpg',
            mime: 'image/jpeg',
            width: 2048,
            height: 1536,
            sizeBytes: 400000,
            sha256: 'ab' * 32,
            position: 1,
            caption: const Value('Mesón'),
            capturedAt: stamp,
            tzOffsetMinutes: -300,
            createdAt: stamp,
            updatedAt: stamp,
          ),
        );
      },
      validateItems: (db) async {
        final reports = await (db.select(
          db.inspectionReports,
        )..orderBy([(r) => OrderingTerm.asc(r.id)])).get();
        expect(reports.map((r) => r.id), ['r1', 'r2']);
        expect(reports.map((r) => r.status), ['draft', 'completed']);
        for (final r in reports) {
          expect(r.checklistVersion, 1);
          expect(r.keysCount, isNull);
          expect(r.accessNotes, '');
          expect(r.contractNumber, isNull);
        }

        final media = await db.select(db.inspectionMedia).getSingle();
        expect(media.id, 'm1');
        expect(media.areaId, 'a1');
        expect(media.caption, 'Mesón');
        expect(media.sizeBytes, 400000);
        expect(media.itemId, isNull);
        expect(media.meterId, isNull);
        expect(media.shotSlot, isNull);

        expect(await db.select(db.inspectionItems).get(), isEmpty);
        expect(await db.select(db.inspectionMeters).get(), isEmpty);
      },
    );
  });

  test('v2 → v3 turns meters into service checks', () async {
    const stamp = '2026-12-01T15:00:00.000Z';
    v2.InspectionMediaCompanion photo(
      String id, {
      String? meterId,
      String caption = '',
    }) => v2.InspectionMediaCompanion.insert(
      id: id,
      reportId: 'r1',
      areaId: 'a1',
      localPath: 'inspections/r1/$id.jpg',
      mime: 'image/jpeg',
      width: 2048,
      height: 1536,
      sizeBytes: 400000,
      sha256: 'ab' * 32,
      position: int.parse(id.substring(1)),
      caption: Value(caption),
      capturedAt: stamp,
      tzOffsetMinutes: -300,
      meterId: Value(meterId),
      createdAt: stamp,
      updatedAt: stamp,
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, db) {
        batch.insert(
          db.inspectionReports,
          v2.InspectionReportsCompanion.insert(
            id: 'r1',
            propertyLabel: 'Apto 101',
            advisorId: 7,
            createdAt: stamp,
            updatedAt: stamp,
          ),
        );
        batch.insert(
          db.inspectionAreas,
          v2.InspectionAreasCompanion.insert(
            id: 'a1',
            reportId: 'r1',
            areaType: 'general',
            displayName: 'General',
            position: 0,
            createdAt: stamp,
            updatedAt: stamp,
          ),
        );
        for (final (id, service, reading, notPresent) in [
          ('e1', 'energy', null, 0),
          ('w1', 'water', 812.25, 0),
          ('g1', 'gas', null, 1),
        ]) {
          batch.insert(
            db.inspectionMeters,
            v2.InspectionMetersCompanion.insert(
              id: id,
              reportId: 'r1',
              service: service,
              reading: Value(reading),
              notPresent: Value(notPresent),
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
        }
        batch.insertAll(db.inspectionMedia, [
          photo('m1', meterId: 'w1'),
          photo('m2', meterId: 'e1', caption: 'Medidor del patio'),
          photo('m3'),
        ]);
      },
      validateItems: (db) async {
        final report = await db.select(db.inspectionReports).getSingle();
        expect(report.hasWater, 1, reason: 'water had a reading');
        expect(report.hasEnergy, 0, reason: 'energy had no reading');
        expect(report.hasGas, 0, reason: 'gas was "No tiene"');

        final media = await (db.select(
          db.inspectionMedia,
        )..orderBy([(m) => OrderingTerm.asc(m.id)])).get();
        expect(media.map((m) => m.id), ['m1', 'm2', 'm3']);
        expect(media.map((m) => m.areaId).toSet(), {'a1'});
        expect(media.map((m) => m.caption), [
          'Contador de agua',
          'Medidor del patio',
          '',
        ]);

        final tables = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE name = 'inspection_meters'",
            )
            .get();
        expect(tables, isEmpty);
      },
    );
  });

  test('v3 → v4 leaves every report unsent', () async {
    const stamp = '2026-12-01T15:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, db) {
        batch.insert(
          db.inspectionReports,
          v3.InspectionReportsCompanion.insert(
            id: 'r1',
            status: const Value('completed'),
            propertyLabel: 'Apto 101',
            advisorId: 7,
            createdAt: stamp,
            updatedAt: stamp,
            completedAt: const Value(stamp),
            hasWater: const Value(1),
          ),
        );
      },
      validateItems: (db) async {
        final report = await db.select(db.inspectionReports).getSingle();
        expect(report.status, 'completed');
        expect(report.hasWater, 1);
        expect(report.syncStatus, 'local');
        expect(report.syncAttempts, 0);
        expect(report.remoteRevision, isNull);
        expect(report.lastSyncAttemptAt, isNull);
        expect(report.syncError, isNull);
      },
    );
  });

  test('v4 → v5 keeps the send state and adds no signoff', () async {
    const stamp = '2026-12-01T15:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, db) {
        batch.insert(
          db.inspectionReports,
          v4.InspectionReportsCompanion.insert(
            id: 'r1',
            status: const Value('completed'),
            propertyLabel: 'Apto 101',
            advisorId: 7,
            createdAt: stamp,
            updatedAt: stamp,
            completedAt: const Value(stamp),
            syncStatus: const Value('queued'),
            syncAttempts: const Value(2),
            syncError: const Value('Sin conexión con el servidor.'),
          ),
        );
      },
      validateItems: (db) async {
        final report = await db.select(db.inspectionReports).getSingle();
        expect(report.syncStatus, 'queued');
        expect(report.syncAttempts, 2);
        expect(report.syncError, 'Sin conexión con el servidor.');
        expect(await db.select(db.inspectionSignoffs).get(), isEmpty);
        expect(await db.select(db.inspectionSignoffFiles).get(), isEmpty);
        expect(await db.select(db.inspectionConsents).get(), isEmpty);
      },
    );
  });
}
