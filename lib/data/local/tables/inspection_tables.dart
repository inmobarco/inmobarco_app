import 'package:drift/drift.dart';

/// Tablas del inventario de inmuebles (esquema v4: checklist por sección,
/// servicios del inmueble y estado de envío a la API).
///
/// Todas las fechas se guardan en UTC. Los ids son UUID v4 generados en el
/// teléfono, para que la sincronización futura no tenga que reasignarlos.
/// Las columnas de sincronización (`synced_at`, `upload_status`, `remote_key`…)
/// existen desde la v1 pero no se usan todavía. Nombres y reglas siguen
/// `docs/inspections/api_sincronizacion.md`.

@DataClassName('InspectionReport')
@TableIndex(name: 'idx_inspection_reports_advisor', columns: {#advisorId})
class InspectionReports extends Table {
  TextColumn get id => text()();

  /// `InspectionReportType`: lo elige el asesor al crear el inventario.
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

  // Columnas de la v2 (al final, como quedan tras ALTER TABLE ADD COLUMN).

  /// Número del contrato de arrendamiento, en mayúsculas.
  TextColumn get contractNumber => text().nullable()();

  /// Versión del catálogo de `inspection_checklist.dart` con la que se hizo.
  IntColumn get checklistVersion => integer().withDefault(const Constant(1))();

  /// Llaves, controles remotos y tarjetas o tags entregados. Null hasta que
  /// el asesor los diligencia; 0 es un valor válido.
  IntColumn get keysCount => integer().nullable()();
  IntColumn get remotesCount => integer().nullable()();
  IntColumn get cardsCount => integer().nullable()();
  TextColumn get accessNotes => text().withDefault(const Constant(''))();

  // Columnas de la v3: servicios con los que cuenta el inmueble
  // (`InspectionService`). Un check cada uno; sin marcar = no lo tiene.
  BoolColumn get hasWater => boolean().withDefault(const Constant(false))();
  BoolColumn get hasEnergy => boolean().withDefault(const Constant(false))();
  BoolColumn get hasGas => boolean().withDefault(const Constant(false))();

  // Columnas de la v4: envío a la API (etapa 4). [syncedAt] (v1) guarda el
  // `submitted_at` que devuelve el servidor.

  /// `InspectionSyncStatus` (`local`, `queued`, `receiving`, `submitted`,
  /// `withdrawn`).
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();

  /// `revision` del último `PUT` aceptado.
  IntColumn get remoteRevision => integer().nullable()();

  /// Intentos de envío desde el último éxito, para espaciar los reintentos.
  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncAttemptAt => dateTime().nullable()();

  /// Último error del envío, para mostrarlo; null si el último paso salió
  /// bien. Nunca lleva URLs firmadas ni tokens.
  TextColumn get syncError => text().nullable()();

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

/// Un elemento del checklist de una sección. Se crean todos, sin estado,
/// al crear la sección.
@DataClassName('InspectionItem')
@TableIndex(name: 'idx_inspection_items_report', columns: {#reportId})
class InspectionItems extends Table {
  TextColumn get id => text()();
  TextColumn get reportId =>
      text().references(InspectionReports, #id, onDelete: KeyAction.cascade)();
  TextColumn get areaId =>
      text().references(InspectionAreas, #id, onDelete: KeyAction.cascade)();

  /// Slug del catálogo (`InspectionChecklist`).
  TextColumn get itemSlug => text()();
  IntColumn get position => integer()();

  /// `InspectionCondition`; null = sin revisar.
  TextColumn get condition => text().nullable()();

  /// Obligatoria en Regular y Malo.
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {areaId, itemSlug},
  ];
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

  /// Elemento de la misma sección que la foto respalda (Regular o Malo).
  TextColumn get itemId => text().nullable().references(
    InspectionItems,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// `InspectionShotSlot`: toma guiada de la sección.
  TextColumn get shotSlot => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  /// Una toma guiada por sección (SQLite admite varios null).
  @override
  List<Set<Column>> get uniqueKeys => [
    {areaId, shotSlot},
  ];

  /// Una foto se liga a lo sumo a un elemento o a una toma.
  @override
  List<String> get customConstraints => [
    'CHECK ((item_id IS NOT NULL) + (shot_slot IS NOT NULL) <= 1)',
  ];
}
