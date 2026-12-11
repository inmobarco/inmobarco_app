import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.steps.dart';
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
    InspectionMeters,
    InspectionMediaItems,
  ],
  daos: [InspectionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'inmobarco_local'));

  @override
  int get schemaVersion => 2;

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
        steps: migrationSteps(from1To2: _from1To2),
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
}
