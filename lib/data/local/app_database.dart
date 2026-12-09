import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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
  tables: [InspectionReports, InspectionAreas, InspectionMediaItems],
  daos: [InspectionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'inmobarco_local'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      // SQLite trae las llaves foráneas apagadas por conexión: sin esto el
      // borrado en cascada no ocurre.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
