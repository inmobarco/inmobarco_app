import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.steps.dart';
import 'daos/inspection_consent_dao.dart';
import 'daos/inspection_dao.dart';
import 'tables/inspection_tables.dart';

part 'app_database.g.dart';

/// Base de datos local de la app (`inmobarco_local.sqlite`, en los documentos
/// de la app).
///
/// Lleva un nombre general porque más adelante puede recibir otras funciones.
/// La app ya está en producción: cada cambio de esquema sube
/// [schemaVersion], se guarda con `dart run drift_dev make-migrations` y se
/// migra paso a paso con su prueba.
@DriftDatabase(
  tables: [
    InspectionReports,
    InspectionAreas,
    InspectionItems,
    InspectionMediaItems,
    InspectionSignoffs,
    InspectionSignoffFiles,
    InspectionConsents,
  ],
  daos: [InspectionDao, InspectionConsentDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'inmobarco_local'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Recrear `inspection_media` con las llaves foráneas encendidas
      // dispararía sus acciones; se apagan mientras dura la migración y
      // `beforeOpen` las vuelve a encender.
      await customStatement('PRAGMA foreign_keys = OFF');
      await m.runMigrationSteps(
        from: from,
        to: to,
        steps: migrationSteps(
          from1To2: _from1To2,
          from2To3: _from2To3,
          from3To4: _from3To4,
          from4To5: _from4To5,
        ),
      );
    },
    beforeOpen: (details) async {
      // SQLite trae las llaves foráneas apagadas por conexión: sin esto el
      // borrado en cascada no ocurre.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// v2: checklist por sección. Los inventarios existentes reciben
  /// `checklist_version` 1; sus elementos y contadores los crea
  /// `InspectionDao.ensureChecklist` al abrirlos.
  static Future<void> _from1To2(Migrator m, Schema2 schema) async {
    await m.createTable(schema.inspectionItems);
    await m.createIndex(schema.idxInspectionItemsReport);
    await m.createTable(schema.inspectionMeters);
    for (final column in [
      schema.inspectionReports.contractNumber,
      schema.inspectionReports.checklistVersion,
      schema.inspectionReports.keysCount,
      schema.inspectionReports.remotesCount,
      schema.inspectionReports.cardsCount,
      schema.inspectionReports.accessNotes,
    ]) {
      await m.addColumn(schema.inspectionReports, column);
    }
    // Las fotos ganan llaves foráneas, un UNIQUE y un CHECK: SQLite solo
    // los agrega recreando la tabla (alterTable copia las filas y rehace sus
    // índices).
    await m.alterTable(
      TableMigration(
        schema.inspectionMedia,
        newColumns: [
          schema.inspectionMedia.itemId,
          schema.inspectionMedia.meterId,
          schema.inspectionMedia.shotSlot,
        ],
      ),
    );
  }

  /// v3: los contadores (lectura, número y foto) se cambian por un check por
  /// servicio en el inventario. Un servicio con lectura queda marcado. Las
  /// fotos de contador quedan como fotos libres de General; si no tenían
  /// descripción reciben "Contador de …" para no perder qué muestran.
  static Future<void> _from2To3(Migrator m, Schema3 schema) async {
    for (final column in [
      schema.inspectionReports.hasWater,
      schema.inspectionReports.hasEnergy,
      schema.inspectionReports.hasGas,
    ]) {
      await m.addColumn(schema.inspectionReports, column);
    }
    final db = m.database;
    for (final (column, service) in [
      ('has_water', 'water'),
      ('has_energy', 'energy'),
      ('has_gas', 'gas'),
    ]) {
      await db.customStatement(
        'UPDATE inspection_reports SET $column = EXISTS ('
        'SELECT 1 FROM inspection_meters m '
        'WHERE m.report_id = inspection_reports.id '
        "AND m.service = '$service' AND m.reading IS NOT NULL)",
      );
    }
    await db.customStatement(
      "UPDATE inspection_media SET caption = 'Contador de ' || ("
      "SELECT CASE m.service WHEN 'energy' THEN 'energía' "
      "WHEN 'water' THEN 'agua' ELSE m.service END "
      'FROM inspection_meters m WHERE m.id = inspection_media.meter_id) '
      "WHERE meter_id IS NOT NULL AND caption = ''",
    );
    // Recrear la tabla quita `meter_id`, su llave foránea y el CHECK viejo.
    await m.alterTable(TableMigration(schema.inspectionMedia));
    await m.deleteTable('inspection_meters');
  }

  /// v4: estado del envío a la API. Todo inventario existente queda `local`
  /// (nunca se ha enviado).
  static Future<void> _from3To4(Migrator m, Schema4 schema) async {
    for (final column in [
      schema.inspectionReports.syncStatus,
      schema.inspectionReports.remoteRevision,
      schema.inspectionReports.syncAttempts,
      schema.inspectionReports.lastSyncAttemptAt,
      schema.inspectionReports.syncError,
    ]) {
      await m.addColumn(schema.inspectionReports, column);
    }
  }

  /// v5: firma del inventario y texto de la autorización. Los inventarios
  /// existentes quedan sin firma: antes de enviarse hay que firmarlos o
  /// decir por qué no tienen firma.
  static Future<void> _from4To5(Migrator m, Schema5 schema) async {
    await m.createTable(schema.inspectionSignoffs);
    await m.createTable(schema.inspectionSignoffFiles);
    await m.createTable(schema.inspectionConsents);
  }
}
