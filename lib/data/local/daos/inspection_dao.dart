import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/inspection_checklist.dart';
import '../../../core/constants/inspection_constants.dart';
import '../../../core/constants/inspection_signoff.dart';
import '../../../domain/models/inspection_label.dart';
import '../../../domain/models/inspection_signer.dart';
import '../app_database.dart';
import '../inspection_snapshot.dart';
import '../tables/inspection_tables.dart';

export '../inspection_snapshot.dart';

part 'inspection_dao.g.dart';

/// Regla del inventario que impidió una operación.
enum InspectionError {
  notFound,
  notDraft,
  notCompleted,

  /// Entregado o dado de baja en el servidor: ya no se puede reabrir.
  alreadySynced,
  photoLimit,

  /// Ya hay [InspectionLimits.maxAreasPerReport] secciones.
  areaLimit,

  /// Finalizar con algo pendiente: ver [InspectionException.validation].
  incomplete,

  /// Eliminar una sección obligatoria.
  requiredAreaLocked,

  /// La toma guiada ya tiene foto.
  shotTaken,

  /// Paso del envío sobre un inventario que no está en cola.
  notQueued,

  /// "Enviar" sin firma ni motivo por el que no tiene firma.
  notSignedOff,

  /// Cambiar la firma de un inventario que ya está en cola de envío.
  sendPending,
}

class InspectionException implements Exception {
  const InspectionException(this.error, {this.validation});
  final InspectionError error;

  /// Con [InspectionError.incomplete]: lo que falta.
  final InspectionValidation? validation;

  @override
  String toString() => validation == null
      ? 'InspectionException(${error.name})'
      : 'InspectionException(${error.name}: ${validation!.issues})';
}

/// Fila de la lista de inventarios.
class InspectionReportSummary {
  const InspectionReportSummary({
    required this.report,
    required this.photoCount,
    required this.sizeBytes,
    this.isSignedOff = false,
  });

  final InspectionReport report;
  final int photoCount;

  /// Firmado o con el motivo por el que no tiene firma.
  final bool isSignedOff;

  /// Lo que ocupan sus fotos en el teléfono: 0 si ya se entregó (sus
  /// fotos se borraron).
  final int sizeBytes;
}

/// Datos de una foto ya comprimida y guardada en disco.
class NewInspectionPhoto {
  const NewInspectionPhoto({
    required this.id,
    required this.reportId,
    required this.localPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sha256,
    required this.capturedAt,
    required this.tzOffsetMinutes,
    this.mime = InspectionMediaSpec.mime,
    this.areaId,
    this.itemId,
    this.shotSlot,
  });

  final String id;
  final String reportId;

  /// Null: la sección del elemento o la primera del inventario.
  final String? areaId;

  /// A lo sumo uno de [itemId] y [shotSlot].
  final String? itemId;
  final InspectionShotSlot? shotSlot;
  final String localPath;
  final String mime;
  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;
  final DateTime capturedAt;
  final int tzOffsetMinutes;
}

/// Firma o foto del firmante ya guardada en disco como JPEG.
class NewSignoffFile {
  const NewSignoffFile({
    required this.id,
    required this.role,
    required this.localPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sha256,
  });

  final String id;
  final InspectionSignoffFileRole role;
  final String localPath;
  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;
}

/// Consultas y transacciones del inventario.
///
/// Las reglas de negocio (solo se edita un borrador, límite de fotos, qué
/// exige finalizar) se validan aquí, dentro de la transacción, además de en
/// la pantalla.
@DriftAccessor(
  tables: [
    InspectionReports,
    InspectionAreas,
    InspectionItems,
    InspectionMediaItems,
    InspectionSignoffs,
    InspectionSignoffFiles,
  ],
)
class InspectionDao extends DatabaseAccessor<AppDatabase>
    with _$InspectionDaoMixin {
  InspectionDao(
    super.db, {
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? const Uuid().v4;

  final DateTime Function() _clock;
  final String Function() _newId;

  DateTime _now() => _clock().toUtc();

  // ---------------------------------------------------------------------------
  // Consultas
  // ---------------------------------------------------------------------------

  /// Inventarios del asesor, los más recientes primero, con su número de
  /// fotos y lo que ocupan.
  Stream<List<InspectionReportSummary>> watchReports(int advisorId) {
    final photoCount = inspectionMediaItems.id.count();
    final sizeBytes = inspectionMediaItems.sizeBytes.sum();
    final signedOff = inspectionSignoffs.reportId.isNotNull();
    final query =
        select(inspectionReports).join([
            leftOuterJoin(
              inspectionMediaItems,
              inspectionMediaItems.reportId.equalsExp(inspectionReports.id),
              useColumns: false,
            ),
            // A lo sumo una fila por inventario: no altera los conteos.
            leftOuterJoin(
              inspectionSignoffs,
              inspectionSignoffs.reportId.equalsExp(inspectionReports.id),
              useColumns: false,
            ),
          ])
          ..addColumns([photoCount, sizeBytes, signedOff])
          ..where(inspectionReports.advisorId.equals(advisorId))
          ..groupBy([inspectionReports.id])
          ..orderBy([OrderingTerm.desc(inspectionReports.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          if (row.readTable(inspectionReports) case final report)
            InspectionReportSummary(
              report: report,
              photoCount: row.read(photoCount) ?? 0,
              sizeBytes: report.syncStatus == InspectionSyncStatus.submitted
                  ? 0
                  : row.read(sizeBytes) ?? 0,
              isSignedOff: row.read(signedOff) ?? false,
            ),
      ],
    );
  }

  Stream<InspectionReport?> watchReport(String reportId) => (select(
    inspectionReports,
  )..where((r) => r.id.equals(reportId))).watchSingleOrNull();

  Future<InspectionReport?> getReport(String reportId) => (select(
    inspectionReports,
  )..where((r) => r.id.equals(reportId))).getSingleOrNull();

  /// Secciones del inventario en orden, incluidas las que no tienen fotos.
  Stream<List<InspectionArea>> watchAreas(String reportId) =>
      _areasQuery(reportId).watch();

  Future<List<InspectionArea>> getAreas(String reportId) =>
      _areasQuery(reportId).get();

  SimpleSelectStatement<$InspectionAreasTable, InspectionArea> _areasQuery(
    String reportId,
  ) => select(inspectionAreas)
    ..where((a) => a.reportId.equals(reportId))
    ..orderBy([(a) => OrderingTerm.asc(a.position)]);

  Future<InspectionArea?> getArea(String areaId) => (select(
    inspectionAreas,
  )..where((a) => a.id.equals(areaId))).getSingleOrNull();

  /// Fotos del inventario en orden de sección y posición, con su etiqueta.
  Stream<List<InspectionPhoto>> watchPhotos(String reportId) =>
      _photosQuery(reportId).watch().map(_toPhotos);

  Future<List<InspectionPhoto>> getPhotos(String reportId) async =>
      _toPhotos(await _photosQuery(reportId).get());

  Future<bool> mediaExists(String mediaId) async =>
      await (select(
        inspectionMediaItems,
      )..where((m) => m.id.equals(mediaId))).getSingleOrNull() !=
      null;

  /// La toma guiada [slot] de la sección ya tiene foto.
  Future<bool> hasShot(String areaId, InspectionShotSlot slot) async =>
      await (select(inspectionMediaItems)..where(
            (m) => m.areaId.equals(areaId) & m.shotSlot.equals(slot.value),
          ))
          .getSingleOrNull() !=
      null;

  Future<int> countPhotos(String reportId) async {
    final count = inspectionMediaItems.id.count();
    final query = selectOnly(inspectionMediaItems)
      ..addColumns([count])
      ..where(inspectionMediaItems.reportId.equals(reportId));
    return (await query.map((row) => row.read(count)).getSingle()) ?? 0;
  }

  JoinedSelectStatement<HasResultSet, dynamic> _photosQuery(String reportId) =>
      select(inspectionMediaItems).join([
          innerJoin(
            inspectionAreas,
            inspectionAreas.id.equalsExp(inspectionMediaItems.areaId),
          ),
        ])
        ..where(inspectionMediaItems.reportId.equals(reportId))
        ..orderBy([
          OrderingTerm.asc(inspectionAreas.position),
          OrderingTerm.asc(inspectionMediaItems.position),
        ]);

  List<InspectionPhoto> _toPhotos(List<TypedResult> rows) {
    final pairs = [
      for (final row in rows)
        (
          media: row.readTable(inspectionMediaItems),
          area: row.readTable(inspectionAreas),
        ),
    ];
    final computed = InspectionLabel.compute(
      pairs,
      id: (p) => p.media.id,
      areaKey: (p) => p.area.id,
      position: (p) => p.media.position,
      areaType: (p) => p.area.areaType,
      instanceNumber: (p) => p.area.instanceNumber,
    );
    return [
      for (final p in pairs)
        InspectionPhoto(
          media: p.media,
          area: p.area,
          label: p.media.label ?? computed[p.media.id]!,
        ),
    ];
  }

  Future<List<InspectionItem>> getItems(String reportId) =>
      (select(inspectionItems).join([
              innerJoin(
                inspectionAreas,
                inspectionAreas.id.equalsExp(inspectionItems.areaId),
              ),
            ])
            ..where(inspectionItems.reportId.equals(reportId))
            ..orderBy([
              OrderingTerm.asc(inspectionAreas.position),
              OrderingTerm.asc(inspectionItems.position),
            ]))
          .map((row) => row.readTable(inspectionItems))
          .get();

  /// Todo el inventario, leído en una transacción. Null si no existe.
  Future<InspectionSnapshot?> getSnapshot(String reportId) =>
      transaction(() async {
        final report = await getReport(reportId);
        if (report == null) return null;
        return InspectionSnapshot(
          report: report,
          areas: await getAreas(reportId),
          items: await getItems(reportId),
          photos: await getPhotos(reportId),
          signoff: await getSignoff(reportId),
          signoffFiles: await getSignoffFiles(reportId),
        );
      });

  /// [getSnapshot] cada vez que cambia cualquier tabla del inventario.
  Stream<InspectionSnapshot?> watchSnapshot(String reportId) => customSelect(
    'SELECT 1',
    readsFrom: {
      inspectionReports,
      inspectionAreas,
      inspectionItems,
      inspectionMediaItems,
      inspectionSignoffs,
      inspectionSignoffFiles,
    },
  ).watch().asyncMap((_) => getSnapshot(reportId));

  Future<InspectionSignoff?> getSignoff(String reportId) => (select(
    inspectionSignoffs,
  )..where((s) => s.reportId.equals(reportId))).getSingleOrNull();

  /// Firma primero, luego la foto.
  Future<List<InspectionSignoffFile>> getSignoffFiles(String reportId) =>
      (select(inspectionSignoffFiles)
            ..where((f) => f.reportId.equals(reportId))
            ..orderBy([(f) => OrderingTerm.desc(f.role)]))
          .get();

  // ---------------------------------------------------------------------------
  // Inventario
  // ---------------------------------------------------------------------------

  /// Crea un borrador con las secciones obligatorias (General, Cocina, Baño,
  /// Sala) y sus elementos del checklist sin estado, en una sola
  /// transacción. Retorna el id del inventario.
  Future<String> createReport({
    required int advisorId,
    required InspectionReportType reportType,
    required String propertyLabel,
    String? propertyIdWasi,
    String? propertyReference,
    String? unitLabel,
  }) {
    final now = _now();
    final reportId = _newId();
    final sections = InspectionAreaCatalog.requiredSections;
    return transaction(() async {
      await into(inspectionReports).insert(
        InspectionReportsCompanion.insert(
          id: reportId,
          reportType: Value(reportType.value),
          checklistVersion: const Value(kChecklistVersion),
          propertyLabel: propertyLabel,
          propertyIdWasi: Value(propertyIdWasi),
          propertyReference: Value(propertyReference),
          unitLabel: Value(unitLabel),
          advisorId: advisorId,
          createdAt: now,
          updatedAt: now,
        ),
      );
      for (var i = 0; i < sections.length; i++) {
        final areaId = _newId();
        await into(inspectionAreas).insert(
          InspectionAreasCompanion.insert(
            id: areaId,
            reportId: reportId,
            areaType: sections[i].slug,
            displayName: sections[i].displayNameFor(1),
            position: i + 1,
            isRequired: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
        await _insertItems(reportId, areaId, sections[i].slug, now);
      }
      return reportId;
    });
  }

  /// Completa un borrador con lo que le falte del checklist actual: la
  /// sección General (primera) y los elementos de cada sección. No cambia lo que ya existe; no hace nada si el inventario
  /// no es borrador. Se llama al abrir el editor.
  Future<void> ensureChecklist(String reportId) => transaction(() async {
    final report = await getReport(reportId);
    if (report == null || report.status != InspectionStatus.draft) return;
    final now = _now();
    final areas = await getAreas(reportId);
    final general = InspectionAreaCatalog.general;
    if (!areas.any((a) => a.areaType == general.slug)) {
      final first = areas.isEmpty ? 1 : areas.first.position;
      await into(inspectionAreas).insert(
        InspectionAreasCompanion.insert(
          id: _newId(),
          reportId: reportId,
          areaType: general.slug,
          displayName: general.displayNameFor(1),
          position: first - 1,
          isRequired: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    final existing = <String, Set<String>>{};
    for (final item in await getItems(reportId)) {
      existing.putIfAbsent(item.areaId, () => {}).add(item.itemSlug);
    }
    for (final area in await getAreas(reportId)) {
      await _insertItems(
        reportId,
        area.id,
        area.areaType,
        now,
        skip: existing[area.id] ?? const {},
      );
    }
    if (report.checklistVersion < kChecklistVersion) {
      await (update(
        inspectionReports,
      )..where((r) => r.id.equals(reportId))).write(
        const InspectionReportsCompanion(
          checklistVersion: Value(kChecklistVersion),
        ),
      );
    }
  });

  Future<void> _insertItems(
    String reportId,
    String areaId,
    String areaType,
    DateTime now, {
    Set<String> skip = const {},
  }) async {
    final catalog = InspectionChecklist.itemsFor(areaType);
    for (var i = 0; i < catalog.length; i++) {
      if (skip.contains(catalog[i].slug)) continue;
      await into(inspectionItems).insert(
        InspectionItemsCompanion.insert(
          id: _newId(),
          reportId: reportId,
          areaId: areaId,
          itemSlug: catalog[i].slug,
          position: i + 1,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  Future<void> setReportType(String reportId, InspectionReportType type) =>
      _updateDraft(
        reportId,
        InspectionReportsCompanion(reportType: Value(type.value)),
      );

  /// Se guarda sin espacios a los lados y en mayúsculas; vacío = null.
  Future<void> updateContractNumber(String reportId, String? contractNumber) {
    final value = contractNumber?.trim().toUpperCase();
    return _updateDraft(
      reportId,
      InspectionReportsCompanion(
        contractNumber: Value(value == null || value.isEmpty ? null : value),
      ),
    );
  }

  /// [count] null = sin diligenciar. De 0 a [InspectionLimits.maxAccessCount].
  Future<void> updateAccessCount(
    String reportId,
    InspectionAccessField field,
    int? count,
  ) {
    if (count != null &&
        (count < 0 || count > InspectionLimits.maxAccessCount)) {
      throw ArgumentError.value(count, 'count', 'out of range');
    }
    final value = Value(count);
    return _updateDraft(reportId, switch (field) {
      InspectionAccessField.keys => InspectionReportsCompanion(
        keysCount: value,
      ),
      InspectionAccessField.remotes => InspectionReportsCompanion(
        remotesCount: value,
      ),
      InspectionAccessField.cards => InspectionReportsCompanion(
        cardsCount: value,
      ),
    });
  }

  /// Check de un servicio del inmueble (General).
  Future<void> setService(
    String reportId,
    InspectionService service,
    bool present,
  ) {
    final value = Value(present);
    return _updateDraft(reportId, switch (service) {
      InspectionService.water => InspectionReportsCompanion(hasWater: value),
      InspectionService.energy => InspectionReportsCompanion(hasEnergy: value),
      InspectionService.gas => InspectionReportsCompanion(hasGas: value),
    });
  }

  Future<void> updateAccessNotes(String reportId, String notes) => _updateDraft(
    reportId,
    InspectionReportsCompanion(accessNotes: Value(notes)),
  );

  Future<void> updateProperty(
    String reportId, {
    required String propertyLabel,
    String? propertyIdWasi,
    String? propertyReference,
  }) => _updateDraft(
    reportId,
    InspectionReportsCompanion(
      propertyLabel: Value(propertyLabel),
      propertyIdWasi: Value(propertyIdWasi),
      propertyReference: Value(propertyReference),
    ),
  );

  Future<void> updateUnitLabel(String reportId, String? unitLabel) =>
      _updateDraft(
        reportId,
        InspectionReportsCompanion(unitLabel: Value(unitLabel)),
      );

  Future<void> updateGeneralNotes(String reportId, String notes) =>
      _updateDraft(
        reportId,
        InspectionReportsCompanion(generalNotes: Value(notes)),
      );

  Future<void> _updateDraft(
    String reportId,
    InspectionReportsCompanion changes,
  ) => transaction(() async {
    await _requireDraft(reportId);
    await (update(inspectionReports)..where((r) => r.id.equals(reportId)))
        .write(changes.copyWith(updatedAt: Value(_now())));
  });

  /// Guarda las etiquetas y marca el inventario como finalizado.
  ///
  /// Exige todo lo de [InspectionValidation]; si falta algo lanza
  /// [InspectionError.incomplete] con la validación.
  Future<void> completeReport(String reportId) => transaction(() async {
    await _requireDraft(reportId);
    final snapshot = (await getSnapshot(reportId))!;
    final validation = snapshot.validate();
    if (!validation.isComplete) {
      throw InspectionException(
        InspectionError.incomplete,
        validation: validation,
      );
    }
    final now = _now();
    for (final photo in snapshot.photos) {
      await (update(
        inspectionMediaItems,
      )..where((m) => m.id.equals(photo.media.id))).write(
        InspectionMediaItemsCompanion(
          label: Value(photo.label),
          updatedAt: Value(now),
        ),
      );
    }
    await (update(
      inspectionReports,
    )..where((r) => r.id.equals(reportId))).write(
      InspectionReportsCompanion(
        status: const Value(InspectionStatus.completed),
        completedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  });

  /// Vuelve a borrador un inventario finalizado que no se ha entregado.
  /// Las etiquetas vuelven a calcularse hasta el próximo "Finalizar". Si el
  /// servidor ya tenía una versión, queda `local` para enviarla de nuevo
  /// (el `PUT` la reemplaza).
  ///
  /// La firma se pierde: valía para lo que se había finalizado. Retorna las
  /// rutas de sus archivos para que quien llama los borre.
  Future<List<String>> reopenReport(String reportId) => transaction(() async {
    final report = await getReport(reportId);
    if (report == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    if (report.status != InspectionStatus.completed) {
      throw const InspectionException(InspectionError.notCompleted);
    }
    if (report.syncedAt != null ||
        InspectionSyncStatus.isFinal(report.syncStatus)) {
      throw const InspectionException(InspectionError.alreadySynced);
    }
    final now = _now();
    await (update(
      inspectionMediaItems,
    )..where((m) => m.reportId.equals(reportId))).write(
      InspectionMediaItemsCompanion(
        label: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await (update(
      inspectionReports,
    )..where((r) => r.id.equals(reportId))).write(
      InspectionReportsCompanion(
        status: const Value(InspectionStatus.draft),
        completedAt: const Value(null),
        syncStatus: const Value(InspectionSyncStatus.local),
        syncAttempts: const Value(0),
        syncError: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await ensureChecklist(reportId);
    return _deleteSignoff(reportId);
  });

  // ---------------------------------------------------------------------------
  // Firma
  // ---------------------------------------------------------------------------

  /// Guarda la firma de un inventario finalizado y sin enviar, con
  /// `signed_at` = ahora. [signer] debe cumplir
  /// [InspectionSignerInput.errors]; se guarda normalizado. Reemplaza una
  /// firma o un motivo anterior y retorna las rutas de sus archivos para
  /// borrarlos.
  Future<List<String>> saveSignature(
    String reportId, {
    required InspectionSignerInput signer,
    required NewSignoffFile signature,
    NewSignoffFile? photo,
    required int consentVersion,
    required int tzOffsetMinutes,
    double? latitude,
    double? longitude,
    double? accuracyM,
  }) {
    final data = signer.normalized();
    final errors = data.errors();
    if (errors.isNotEmpty) {
      throw ArgumentError.value(errors.values.join(' '), 'signer');
    }
    if (signature.role != InspectionSignoffFileRole.signature ||
        (photo != null && photo.role != InspectionSignoffFileRole.photo)) {
      throw ArgumentError('Signoff files with the wrong role');
    }
    return transaction(() async {
      await _requireSignable(reportId);
      final old = await _deleteSignoff(reportId);
      final now = _now();
      await into(inspectionSignoffs).insert(
        InspectionSignoffsCompanion.insert(
          reportId: reportId,
          fullName: Value(data.fullName),
          documentType: Value(data.documentType!.value),
          documentNumber: Value(data.documentNumber),
          phone: Value(data.phone),
          capacity: Value(data.capacity!.value),
          companyName: Value(data.companyName),
          companyNit: Value(data.companyNit),
          signedAt: Value(now),
          tzOffsetMinutes: Value(tzOffsetMinutes),
          latitude: Value(latitude),
          longitude: Value(longitude),
          accuracyM: Value(accuracyM),
          consentVersion: Value(consentVersion),
          createdAt: now,
        ),
      );
      for (final file in [signature, ?photo]) {
        await into(inspectionSignoffFiles).insert(
          InspectionSignoffFilesCompanion.insert(
            id: file.id,
            reportId: reportId,
            role: file.role.value,
            localPath: file.localPath,
            mime: InspectionMediaSpec.mime,
            width: file.width,
            height: file.height,
            sizeBytes: file.sizeBytes,
            sha256: file.sha256,
            createdAt: now,
          ),
        );
      }
      return old;
    });
  }

  /// El inventario va sin firma por [reason]. Reemplaza una firma anterior y
  /// retorna las rutas de sus archivos para borrarlos.
  Future<List<String>> saveUnsigned(
    String reportId, {
    required InspectionUnsignedReason reason,
    String notes = '',
  }) {
    final trimmed = notes.trim();
    if (trimmed.length > InspectionSignoffLimits.unsignedNotesMax) {
      throw ArgumentError.value(trimmed.length, 'notes', 'too long');
    }
    return transaction(() async {
      await _requireSignable(reportId);
      final old = await _deleteSignoff(reportId);
      await into(inspectionSignoffs).insert(
        InspectionSignoffsCompanion.insert(
          reportId: reportId,
          unsignedReason: Value(reason.value),
          unsignedNotes: Value(trimmed),
          createdAt: _now(),
        ),
      );
      return old;
    });
  }

  /// Finalizado, sin entregar y fuera de la cola: la firma solo cambia antes
  /// de "Enviar" (o después de un error que sacó el inventario de la cola).
  Future<void> _requireSignable(String reportId) async {
    final report = await getReport(reportId);
    if (report == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    if (report.status != InspectionStatus.completed) {
      throw const InspectionException(InspectionError.notCompleted);
    }
    if (InspectionSyncStatus.isFinal(report.syncStatus)) {
      throw const InspectionException(InspectionError.alreadySynced);
    }
    if (InspectionSyncStatus.isPending(report.syncStatus)) {
      throw const InspectionException(InspectionError.sendPending);
    }
  }

  /// Borra la firma (sus archivos en cascada) y retorna sus rutas.
  Future<List<String>> _deleteSignoff(String reportId) async {
    final paths = [
      for (final file in await getSignoffFiles(reportId)) file.localPath,
    ];
    await (delete(
      inspectionSignoffs,
    )..where((s) => s.reportId.equals(reportId))).go();
    return paths;
  }

  // ---------------------------------------------------------------------------
  // Envío a la API (etapa 4)
  // ---------------------------------------------------------------------------

  /// Inventarios del asesor en cola de envío ("Enviar" ya tocado, sin
  /// entregar), los más antiguos primero.
  Future<List<InspectionReport>> reportsToSync(int advisorId) =>
      (select(inspectionReports)
            ..where(
              (r) =>
                  r.advisorId.equals(advisorId) &
                  r.status.equals(InspectionStatus.completed) &
                  r.syncStatus.isIn(const [
                    InspectionSyncStatus.queued,
                    InspectionSyncStatus.receiving,
                  ]),
            )
            ..orderBy([(r) => OrderingTerm.asc(r.completedAt)]))
          .get();

  /// Inventarios del asesor que el servidor no tiene entregados: borradores,
  /// finalizados sin enviar y a medio enviar. Son los que se pierden al
  /// cerrar sesión.
  Future<int> countUnsent(int advisorId) async {
    final count = inspectionReports.id.count();
    final row =
        await (selectOnly(inspectionReports)
              ..addColumns([count])
              ..where(
                inspectionReports.advisorId.equals(advisorId) &
                    inspectionReports.syncStatus.isNotIn(const [
                      InspectionSyncStatus.submitted,
                      InspectionSyncStatus.withdrawn,
                    ]),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  /// "Enviar": pone en cola un inventario finalizado y sin entregar. Borra
  /// el error y los intentos para que salga ya. Si ya estaba a medio enviar,
  /// sigue desde ahí. Lanza [InspectionError.notCompleted] si es borrador,
  /// [InspectionError.alreadySynced] si ya se entregó y
  /// [InspectionError.notSignedOff] si falta firmarlo.
  Future<void> queueForSend(String reportId) => transaction(() async {
    final report = await getReport(reportId);
    if (report == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    if (report.status != InspectionStatus.completed) {
      throw const InspectionException(InspectionError.notCompleted);
    }
    if (InspectionSyncStatus.isFinal(report.syncStatus)) {
      throw const InspectionException(InspectionError.alreadySynced);
    }
    if (await getSignoff(reportId) == null) {
      throw const InspectionException(InspectionError.notSignedOff);
    }
    await (update(
      inspectionReports,
    )..where((r) => r.id.equals(reportId))).write(
      InspectionReportsCompanion(
        syncStatus: Value(
          report.syncStatus == InspectionSyncStatus.receiving
              ? InspectionSyncStatus.receiving
              : InspectionSyncStatus.queued,
        ),
        syncAttempts: const Value(0),
        lastSyncAttemptAt: const Value(null),
        syncError: const Value(null),
      ),
    );
  });

  /// Un error que reintentar no arregla: sale de la cola (`local`) con
  /// [error] para que el asesor lo vea y vuelva a tocar "Enviar" o lo
  /// reabra.
  Future<void> markSendFailed(String reportId, String error) =>
      transaction(() async {
        final report = await _requireSyncable(reportId);
        await (update(
          inspectionReports,
        )..where((r) => r.id.equals(reportId))).write(
          InspectionReportsCompanion(
            syncStatus: const Value(InspectionSyncStatus.local),
            syncAttempts: Value(report.syncAttempts + 1),
            lastSyncAttemptAt: Value(_now()),
            syncError: Value(error),
          ),
        );
      });

  /// El servidor aceptó el `PUT`: guarda la revisión y deja el estado de
  /// cada foto como lo dice el servidor (las de [pendingMediaIds] faltan por
  /// subir; las demás ya las tiene). Lanza [InspectionError.notCompleted] si
  /// el inventario se reabrió mientras tanto.
  Future<void> markReceived(
    String reportId, {
    required int revision,
    required Iterable<String> pendingMediaIds,
  }) => transaction(() async {
    await _requireSyncable(reportId);
    final now = _now();
    final pending = pendingMediaIds.toSet();
    await (update(
      inspectionMediaItems,
    )..where((m) => m.reportId.equals(reportId) & m.id.isIn(pending))).write(
      InspectionMediaItemsCompanion(
        uploadStatus: const Value(InspectionUploadStatus.local),
        uploadedAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await _confirmMedia(
      reportId,
      (m) =>
          m.reportId.equals(reportId) &
          m.id.isNotIn(pending) &
          m.uploadStatus.equals(InspectionUploadStatus.local),
      now,
    );
    await _setSignoffFilesStatus(
      (f) => f.reportId.equals(reportId) & f.id.isIn(pending),
      confirmed: false,
      now: now,
    );
    await _setSignoffFilesStatus(
      (f) => f.reportId.equals(reportId) & f.id.isNotIn(pending),
      confirmed: true,
      now: now,
    );
    await _writeSync(
      reportId,
      InspectionReportsCompanion(
        syncStatus: const Value(InspectionSyncStatus.receiving),
        remoteRevision: Value(revision),
      ),
    );
  });

  /// Fotos que el servidor confirmó en R2 (`confirmed` de `confirm`, o
  /// `already_confirmed` de `upload-urls`). Ignora ids de otro inventario.
  Future<void> markMediaConfirmed(String reportId, Iterable<String> mediaIds) =>
      transaction(() async {
        await _requireSyncable(reportId);
        final ids = mediaIds.toSet();
        final now = _now();
        await _confirmMedia(
          reportId,
          (m) =>
              m.reportId.equals(reportId) &
              m.id.isIn(ids) &
              m.uploadStatus.equals(InspectionUploadStatus.local),
          now,
        );
        await _setSignoffFilesStatus(
          (f) => f.reportId.equals(reportId) & f.id.isIn(ids),
          confirmed: true,
          now: now,
        );
        await _writeSync(reportId, const InspectionReportsCompanion());
      });

  /// Fotos que el servidor dice que faltan (`missing`, `size_mismatch` o un
  /// 409 de `submit`): vuelven a subirse.
  Future<void> markMediaPending(String reportId, Iterable<String> mediaIds) =>
      transaction(() async {
        await _requireSyncable(reportId);
        final ids = mediaIds.toSet();
        final now = _now();
        await (update(
          inspectionMediaItems,
        )..where((m) => m.reportId.equals(reportId) & m.id.isIn(ids))).write(
          InspectionMediaItemsCompanion(
            uploadStatus: const Value(InspectionUploadStatus.local),
            uploadedAt: const Value(null),
            updatedAt: Value(now),
          ),
        );
        await _setSignoffFilesStatus(
          (f) => f.reportId.equals(reportId) & f.id.isIn(ids),
          confirmed: false,
          now: now,
        );
      });

  /// Entregado: [submittedAt] es el `submitted_at` del servidor.
  Future<void> markSubmitted(String reportId, DateTime submittedAt) =>
      transaction(() async {
        await _requireSyncable(reportId);
        final now = _now();
        await _confirmMedia(
          reportId,
          (m) =>
              m.reportId.equals(reportId) &
              m.uploadStatus.equals(InspectionUploadStatus.local),
          now,
        );
        await _setSignoffFilesStatus(
          (f) =>
              f.reportId.equals(reportId) &
              f.uploadStatus.equals(InspectionUploadStatus.local),
          confirmed: true,
          now: now,
        );
        await _writeSync(
          reportId,
          InspectionReportsCompanion(
            syncStatus: const Value(InspectionSyncStatus.submitted),
            syncedAt: Value(submittedAt.toUtc()),
          ),
        );
      });

  /// La oficina lo dio de baja o lo eliminó (409): no se vuelve a enviar.
  Future<void> markWithdrawn(String reportId) => transaction(() async {
    await _requireSyncable(reportId);
    await _writeSync(
      reportId,
      const InspectionReportsCompanion(
        syncStatus: Value(InspectionSyncStatus.withdrawn),
      ),
    );
  });

  /// Un intento de envío que falló y se reintentará: suma el intento y
  /// guarda [error] para mostrarlo. No cambia el estado. No hace nada si el
  /// inventario ya no está en cola.
  Future<void> recordSyncFailure(String reportId, String error) async {
    final report = await getReport(reportId);
    if (report == null || !InspectionSyncStatus.isPending(report.syncStatus)) {
      return;
    }
    await (update(
      inspectionReports,
    )..where((r) => r.id.equals(reportId))).write(
      InspectionReportsCompanion(
        syncAttempts: Value(report.syncAttempts + 1),
        lastSyncAttemptAt: Value(_now()),
        syncError: Value(error),
      ),
    );
  }

  /// En cola de envío; si no, [InspectionException]. Así un envío que se
  /// quedó atrás (el inventario se reabrió, se borró o salió de la cola) no
  /// cambia nada.
  Future<InspectionReport> _requireSyncable(String reportId) async {
    final report = await getReport(reportId);
    if (report == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    if (report.status != InspectionStatus.completed) {
      throw const InspectionException(InspectionError.notCompleted);
    }
    if (InspectionSyncStatus.isFinal(report.syncStatus)) {
      throw const InspectionException(InspectionError.alreadySynced);
    }
    if (!InspectionSyncStatus.isPending(report.syncStatus)) {
      throw const InspectionException(InspectionError.notQueued);
    }
    return report;
  }

  Future<void> _confirmMedia(
    String reportId,
    Expression<bool> Function($InspectionMediaItemsTable m) filter,
    DateTime now,
  ) => (update(inspectionMediaItems)..where(filter)).write(
    InspectionMediaItemsCompanion(
      uploadStatus: const Value(InspectionUploadStatus.confirmed),
      uploadedAt: Value(now),
      updatedAt: Value(now),
    ),
  );

  Future<void> _setSignoffFilesStatus(
    Expression<bool> Function($InspectionSignoffFilesTable f) filter, {
    required bool confirmed,
    required DateTime now,
  }) => (update(inspectionSignoffFiles)..where(filter)).write(
    InspectionSignoffFilesCompanion(
      uploadStatus: Value(
        confirmed
            ? InspectionUploadStatus.confirmed
            : InspectionUploadStatus.local,
      ),
      uploadedAt: Value(confirmed ? now : null),
    ),
  );

  /// Un paso del envío que salió bien: borra el error y los intentos.
  /// `updated_at` no cambia: el contenido del inventario es el mismo.
  Future<void> _writeSync(
    String reportId,
    InspectionReportsCompanion changes,
  ) => (update(inspectionReports)..where((r) => r.id.equals(reportId))).write(
    changes.copyWith(
      syncAttempts: const Value(0),
      lastSyncAttemptAt: Value(_now()),
      syncError: const Value(null),
    ),
  );

  /// Borra el inventario; secciones y fotos caen en cascada. Los archivos
  /// los borra quien llama.
  Future<void> deleteReport(String reportId) =>
      (delete(inspectionReports)..where((r) => r.id.equals(reportId))).go();

  /// Borra todos los inventarios del asesor (al cerrar sesión). Retorna sus
  /// ids, para que quien llama borre sus carpetas.
  Future<List<String>> deleteReportsOfAdvisor(int advisorId) =>
      transaction(() async {
        final ids =
            await (selectOnly(inspectionReports)
                  ..addColumns([inspectionReports.id])
                  ..where(inspectionReports.advisorId.equals(advisorId)))
                .map((row) => row.read(inspectionReports.id)!)
                .get();
        await (delete(
          inspectionReports,
        )..where((r) => r.advisorId.equals(advisorId))).go();
        return ids;
      });

  /// Ids de todos los inventarios guardados, de cualquier asesor.
  Future<Set<String>> allReportIds() async => {
    ...await (selectOnly(inspectionReports)..addColumns([inspectionReports.id]))
        .map((row) => row.read(inspectionReports.id)!)
        .get(),
  };

  // ---------------------------------------------------------------------------
  // Secciones
  // ---------------------------------------------------------------------------

  /// Agrega al final una sección opcional del tipo [areaType] (un slug de
  /// [InspectionAreaCatalog.sections]). Si ya hay del mismo tipo, recibe el
  /// número siguiente al mayor ("Baño 2"). Retorna su id.
  Future<String> addArea(String reportId, String areaType) {
    final type = InspectionAreaCatalog.find(areaType);
    if (type == null) {
      throw ArgumentError.value(areaType, 'areaType', 'not in the catalog');
    }
    return transaction(() async {
      await _requireDraft(reportId);
      final areas = await getAreas(reportId);
      if (areas.length >= InspectionLimits.maxAreasPerReport) {
        throw const InspectionException(InspectionError.areaLimit);
      }
      var instance = 0;
      var position = 0;
      for (final area in areas) {
        if (area.areaType == type.slug && area.instanceNumber > instance) {
          instance = area.instanceNumber;
        }
        if (area.position > position) position = area.position;
      }
      instance++;

      final now = _now();
      final areaId = _newId();
      await into(inspectionAreas).insert(
        InspectionAreasCompanion.insert(
          id: areaId,
          reportId: reportId,
          areaType: type.slug,
          instanceNumber: Value(instance),
          displayName: type.displayNameFor(instance),
          position: position + 1,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _insertItems(reportId, areaId, type.slug, now);
      await _touchReport(reportId, now);
      return areaId;
    });
  }

  /// Cambia el nombre visible. No cambia las etiquetas: dependen del tipo y
  /// del número de la sección, no del nombre.
  Future<void> renameArea(String areaId, String displayName) {
    final name = displayName.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(displayName, 'displayName', 'is blank');
    }
    return _updateAreaDraft(
      areaId,
      InspectionAreasCompanion(displayName: Value(name)),
    );
  }

  Future<void> updateAreaNotes(String areaId, String notes) =>
      _updateAreaDraft(areaId, InspectionAreasCompanion(notes: Value(notes)));

  /// Borra una sección opcional con sus elementos y sus fotos (en cascada).
  /// Retorna las fotos borradas, para que quien llama borre sus archivos.
  Future<List<InspectionMedia>> deleteArea(String areaId) =>
      transaction(() async {
        final area = await _requireArea(areaId);
        await _requireDraft(area.reportId);
        if (area.isRequired) {
          throw const InspectionException(InspectionError.requiredAreaLocked);
        }
        final media = await (select(
          inspectionMediaItems,
        )..where((m) => m.areaId.equals(areaId))).get();
        await (delete(inspectionAreas)..where((a) => a.id.equals(areaId))).go();
        await _touchReport(area.reportId, _now());
        return media;
      });

  Future<void> _updateAreaDraft(
    String areaId,
    InspectionAreasCompanion changes,
  ) => transaction(() async {
    final area = await _requireArea(areaId);
    await _requireDraft(area.reportId);
    final now = _now();
    await (update(inspectionAreas)..where((a) => a.id.equals(areaId))).write(
      changes.copyWith(updatedAt: Value(now)),
    );
    await _touchReport(area.reportId, now);
  });

  // ---------------------------------------------------------------------------
  // Checklist
  // ---------------------------------------------------------------------------

  /// [condition] null deja el elemento sin revisar. La nota se conserva.
  Future<void> setItemCondition(
    String itemId,
    InspectionCondition? condition,
  ) => _updateItemDraft(
    itemId,
    InspectionItemsCompanion(condition: Value(condition?.value)),
  );

  Future<void> updateItemNotes(String itemId, String notes) =>
      _updateItemDraft(itemId, InspectionItemsCompanion(notes: Value(notes)));

  /// "Todo en buen estado": marca Bueno los elementos de la sección que
  /// siguen sin revisar. Retorna cuántos marcó.
  Future<int> markAllGood(String areaId) => transaction(() async {
    final area = await _requireArea(areaId);
    await _requireDraft(area.reportId);
    final now = _now();
    final count =
        await (update(
          inspectionItems,
        )..where((i) => i.areaId.equals(areaId) & i.condition.isNull())).write(
          InspectionItemsCompanion(
            condition: Value(InspectionCondition.good.value),
            updatedAt: Value(now),
          ),
        );
    if (count > 0) await _touchReport(area.reportId, now);
    return count;
  });

  Future<void> _updateItemDraft(
    String itemId,
    InspectionItemsCompanion changes,
  ) => transaction(() async {
    final item = await _requireItem(itemId);
    await _requireDraft(item.reportId);
    final now = _now();
    await (update(inspectionItems)..where((i) => i.id.equals(itemId))).write(
      changes.copyWith(updatedAt: Value(now)),
    );
    await _touchReport(item.reportId, now);
  });

  // ---------------------------------------------------------------------------
  // Fotos
  // ---------------------------------------------------------------------------

  /// Inserta la foto al final de su sección (`position` = máximo + 1),
  /// ligada a lo sumo a un elemento o una toma guiada.
  ///
  /// La foto de un elemento va en la sección del elemento. Si el elemento o
  /// la sección ya no existen lanza [InspectionError.notFound]; si la toma ya tiene foto,
  /// [InspectionError.shotTaken].
  Future<void> insertPhoto(
    NewInspectionPhoto photo, {
    int maxPhotos = InspectionConstants.maxPhotosPerReport,
  }) {
    if (photo.itemId != null && photo.shotSlot != null) {
      throw ArgumentError('A photo links to one item or shot at most');
    }
    return transaction(() async {
      await _requireDraft(photo.reportId);
      if (await countPhotos(photo.reportId) >= maxPhotos) {
        throw const InspectionException(InspectionError.photoLimit);
      }
      final area = await _photoArea(photo);
      final slot = photo.shotSlot;
      if (slot != null) {
        if (!InspectionChecklist.shotSlotsFor(area.areaType).contains(slot)) {
          throw ArgumentError.value(
            slot.value,
            'shotSlot',
            'not a shot of ${area.areaType}',
          );
        }
        if (await hasShot(area.id, slot)) {
          throw const InspectionException(InspectionError.shotTaken);
        }
      }
      await _insertMedia(photo, area.id);
    });
  }

  /// Sección donde va la foto, validando que sus vínculos sean del mismo
  /// inventario.
  Future<InspectionArea> _photoArea(NewInspectionPhoto photo) async {
    String? areaId = photo.areaId;
    if (photo.itemId != null) {
      final item = await _requireItem(photo.itemId!);
      if (item.reportId != photo.reportId ||
          (areaId != null && areaId != item.areaId)) {
        throw const InspectionException(InspectionError.notFound);
      }
      areaId = item.areaId;
    }
    if (areaId == null) {
      final areas = await getAreas(photo.reportId);
      if (areas.isEmpty) {
        throw const InspectionException(InspectionError.notFound);
      }
      return areas.first;
    }
    final area = await _requireArea(areaId);
    if (area.reportId != photo.reportId) {
      throw const InspectionException(InspectionError.notFound);
    }
    return area;
  }

  Future<void> _insertMedia(NewInspectionPhoto photo, String areaId) async {
    final current = await _maxPhotoPosition(areaId);
    final now = _now();
    await into(inspectionMediaItems).insert(
      InspectionMediaItemsCompanion.insert(
        id: photo.id,
        reportId: photo.reportId,
        areaId: areaId,
        kind: const Value(InspectionMediaKind.photo),
        localPath: photo.localPath,
        mime: photo.mime,
        width: photo.width,
        height: photo.height,
        sizeBytes: photo.sizeBytes,
        sha256: photo.sha256,
        position: current + 1,
        capturedAt: photo.capturedAt.toUtc(),
        tzOffsetMinutes: photo.tzOffsetMinutes,
        uploadStatus: const Value(InspectionUploadStatus.local),
        itemId: Value(photo.itemId),
        shotSlot: Value(photo.shotSlot?.value),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _touchReport(photo.reportId, now);
  }

  Future<void> updateCaption(String mediaId, String caption) =>
      transaction(() async {
        final media = await _requireMedia(mediaId);
        await _requireDraft(media.reportId);
        final now = _now();
        await (update(
          inspectionMediaItems,
        )..where((m) => m.id.equals(mediaId))).write(
          InspectionMediaItemsCompanion(
            caption: Value(caption),
            updatedAt: Value(now),
          ),
        );
        await _touchReport(media.reportId, now);
      });

  /// Borra la foto y corre una posición las siguientes de su sección.
  /// Retorna la fila borrada, para que quien llama borre su archivo.
  Future<InspectionMedia> deletePhoto(String mediaId) => transaction(() async {
    final media = await _requireMedia(mediaId);
    await _requireDraft(media.reportId);
    final now = _now();
    await (delete(
      inspectionMediaItems,
    )..where((m) => m.id.equals(mediaId))).go();
    await _closeGap(media, now);
    await _touchReport(media.reportId, now);
    return media;
  });

  /// Corre una posición las fotos que estaban después de [removed] en su
  /// sección, que ya no está en ella.
  Future<void> _closeGap(InspectionMedia removed, DateTime now) =>
      (update(inspectionMediaItems)..where(
            (m) =>
                m.areaId.equals(removed.areaId) &
                m.position.isBiggerThanValue(removed.position),
          ))
          .write(
            InspectionMediaItemsCompanion.custom(
              position: inspectionMediaItems.position - const Constant(1),
              updatedAt: Variable(now),
            ),
          );

  /// Posición de la última foto de la sección, o 0 si no tiene.
  Future<int> _maxPhotoPosition(String areaId) async {
    final maxPosition = inspectionMediaItems.position.max();
    final current =
        await (selectOnly(inspectionMediaItems)
              ..addColumns([maxPosition])
              ..where(inspectionMediaItems.areaId.equals(areaId)))
            .map((row) => row.read(maxPosition))
            .getSingle();
    return current ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Auxiliares
  // ---------------------------------------------------------------------------

  Future<InspectionReport> _requireDraft(String reportId) async {
    final report = await getReport(reportId);
    if (report == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    if (report.status != InspectionStatus.draft) {
      throw const InspectionException(InspectionError.notDraft);
    }
    return report;
  }

  Future<InspectionMedia> _requireMedia(String mediaId) async {
    final media = await (select(
      inspectionMediaItems,
    )..where((m) => m.id.equals(mediaId))).getSingleOrNull();
    if (media == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    return media;
  }

  Future<InspectionItem> _requireItem(String itemId) async {
    final item = await (select(
      inspectionItems,
    )..where((i) => i.id.equals(itemId))).getSingleOrNull();
    if (item == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    return item;
  }

  Future<InspectionArea> _requireArea(String areaId) async {
    final area = await getArea(areaId);
    if (area == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    return area;
  }

  Future<void> _touchReport(String reportId, DateTime now) =>
      (update(inspectionReports)..where((r) => r.id.equals(reportId))).write(
        InspectionReportsCompanion(updatedAt: Value(now)),
      );
}
