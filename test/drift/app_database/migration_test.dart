import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/data/local/app_database.dart';

import 'generated/schema.dart';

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

  test('a fresh install matches the saved v1 schema', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 1);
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
}
