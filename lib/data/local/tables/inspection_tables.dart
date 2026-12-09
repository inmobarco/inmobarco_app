import 'package:drift/drift.dart';

/// Tablas del inventario de inmuebles (esquema v1).
///
/// Todas las fechas se guardan en UTC. Los ids son UUID v4 generados en el
/// teléfono, para que la sincronización futura no tenga que reasignarlos.
/// Las columnas de sincronización (`synced_at`, `upload_status`, `remote_key`…)
/// existen desde la v1 pero no se usan todavía.

@DataClassName('InspectionReport')
@TableIndex(name: 'idx_inspection_reports_advisor', columns: {#advisorId})
class InspectionReports extends Table {
  TextColumn get id => text()();

  /// `move_in`; más adelante `move_out` y `periodic`.
  TextColumn get reportType => text().withDefault(const Constant('move_in'))();

  /// `draft` / `completed`.
  TextColumn get status => text().withDefault(const Constant('draft'))();

  /// `Apartment.id` de la caché de Wasi. Null si el inmueble se escribió a mano.
  TextColumn get propertyIdWasi => text().nullable()();

  /// `Apartment.reference`.
  TextColumn get propertyReference => text().nullable()();

  /// Título y dirección tal como estaban al elegir el inmueble.
  TextColumn get propertyLabel => text()();

  /// Apartamento o torre.
  TextColumn get unitLabel => text().nullable()();
  TextColumn get generalNotes => text().withDefault(const Constant(''))();
  IntColumn get advisorId => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InspectionArea')
@TableIndex(name: 'idx_inspection_areas_report', columns: {#reportId})
class InspectionAreas extends Table {
  TextColumn get id => text()();
  TextColumn get reportId =>
      text().references(InspectionReports, #id, onDelete: KeyAction.cascade)();

  /// Slug del catálogo (`general`, `cocina`, `bano`…).
  TextColumn get areaType => text()();

  /// 1, 2, 3… para secciones del mismo tipo.
  IntColumn get instanceNumber => integer().withDefault(const Constant(1))();
  TextColumn get displayName => text()();
  IntColumn get position => integer()();
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InspectionMedia')
@TableIndex(name: 'idx_inspection_media_report', columns: {#reportId})
@TableIndex(name: 'idx_inspection_media_area', columns: {#areaId})
class InspectionMediaItems extends Table {
  @override
  String get tableName => 'inspection_media';

  /// También es el nombre del archivo.
  TextColumn get id => text()();
  TextColumn get reportId =>
      text().references(InspectionReports, #id, onDelete: KeyAction.cascade)();
  TextColumn get areaId =>
      text().references(InspectionAreas, #id, onDelete: KeyAction.cascade)();

  /// `photo`; más adelante `video`.
  TextColumn get kind => text().withDefault(const Constant('photo'))();

  /// Relativa a los documentos de la app: `inspections/{report}/{id}.jpg`.
  TextColumn get localPath => text()();
  TextColumn get mime => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();

  /// Orden dentro de la sección, sin huecos (1, 2, 3…).
  IntColumn get position => integer()();

  /// Etiqueta (`foto_1`, `cocina_2`…). Solo se guarda al finalizar; en
  /// borrador se calcula a partir de [position].
  TextColumn get label => text().nullable()();
  TextColumn get caption => text().withDefault(const Constant(''))();
  DateTimeColumn get capturedAt => dateTime()();
  IntColumn get tzOffsetMinutes => integer()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracyM => real().nullable()();

  /// Siempre `local` en las etapas 1 y 2.
  TextColumn get uploadStatus => text().withDefault(const Constant('local'))();
  TextColumn get remoteKey => text().nullable()();
  DateTimeColumn get uploadedAt => dateTime().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
