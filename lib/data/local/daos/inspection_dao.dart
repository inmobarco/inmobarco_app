import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/inspection_constants.dart';
import '../../../domain/models/inspection_label.dart';
import '../app_database.dart';
import '../tables/inspection_tables.dart';

part 'inspection_dao.g.dart';

/// Regla del inventario que impidió una operación.
enum InspectionError {
  notFound,
  notDraft,
  notCompleted,
  alreadySynced,
  photoLimit,
  missingProperty,
  noPhotos,
}

class InspectionException implements Exception {
  const InspectionException(this.error);
  final InspectionError error;

  @override
  String toString() => 'InspectionException(${error.name})';
}

/// Fila de la lista de inventarios.
class InspectionReportSummary {
  const InspectionReportSummary({
    required this.report,
    required this.photoCount,
  });

  final InspectionReport report;
  final int photoCount;
}

/// Foto con su sección y su etiqueta: la guardada si el inventario está
/// finalizado, o la calculada si es borrador.
class InspectionPhoto {
  const InspectionPhoto({
    required this.media,
    required this.area,
    required this.label,
  });

  final InspectionMedia media;
  final InspectionArea area;
  final String label;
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
  });

  final String id;
  final String reportId;

  /// Null: la primera sección del inventario (`general` en la etapa 1).
  final String? areaId;
  final String localPath;
  final String mime;
  final int width;
  final int height;
  final int sizeBytes;
  final String sha256;
  final DateTime capturedAt;
  final int tzOffsetMinutes;
}

/// Consultas y transacciones del inventario.
///
/// Las reglas de negocio (solo se edita un borrador, límite de fotos, qué
/// exige finalizar) se validan aquí, dentro de la transacción, además de en
/// la pantalla.
@DriftAccessor(
  tables: [InspectionReports, InspectionAreas, InspectionMediaItems],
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

  /// Inventarios del asesor, los más recientes primero, con su número de fotos.
  Stream<List<InspectionReportSummary>> watchReports(int advisorId) {
    final photoCount = inspectionMediaItems.id.count();
    final query =
        select(inspectionReports).join([
            leftOuterJoin(
              inspectionMediaItems,
              inspectionMediaItems.reportId.equalsExp(inspectionReports.id),
              useColumns: false,
            ),
          ])
          ..addColumns([photoCount])
          ..where(inspectionReports.advisorId.equals(advisorId))
          ..groupBy([inspectionReports.id])
          ..orderBy([OrderingTerm.desc(inspectionReports.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          InspectionReportSummary(
            report: row.readTable(inspectionReports),
            photoCount: row.read(photoCount) ?? 0,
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

  Future<List<InspectionArea>> getAreas(String reportId) =>
      (select(inspectionAreas)
            ..where((a) => a.reportId.equals(reportId))
            ..orderBy([(a) => OrderingTerm.asc(a.position)]))
          .get();

  /// Fotos del inventario en orden de sección y posición, con su etiqueta.
  Stream<List<InspectionPhoto>> watchPhotos(String reportId) =>
      _photosQuery(reportId).watch().map(_toPhotos);

  Future<List<InspectionPhoto>> getPhotos(String reportId) async =>
      _toPhotos(await _photosQuery(reportId).get());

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

  // ---------------------------------------------------------------------------
  // Inventario
  // ---------------------------------------------------------------------------

  /// Crea un borrador con su sección `general`, en una sola transacción.
  /// Retorna el id del inventario.
  Future<String> createReport({
    required int advisorId,
    required String propertyLabel,
    String? propertyIdWasi,
    String? propertyReference,
    String? unitLabel,
  }) {
    final now = _now();
    final reportId = _newId();
    const general = InspectionAreaCatalog.general;
    return transaction(() async {
      await into(inspectionReports).insert(
        InspectionReportsCompanion.insert(
          id: reportId,
          propertyLabel: propertyLabel,
          propertyIdWasi: Value(propertyIdWasi),
          propertyReference: Value(propertyReference),
          unitLabel: Value(unitLabel),
          advisorId: advisorId,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await into(inspectionAreas).insert(
        InspectionAreasCompanion.insert(
          id: _newId(),
          reportId: reportId,
          areaType: general.slug,
          displayName: general.name,
          position: 1,
          isRequired: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
      return reportId;
    });
  }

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
  /// Exige inmueble y al menos una foto.
  Future<void> completeReport(String reportId) => transaction(() async {
    final report = await _requireDraft(reportId);
    if (report.propertyLabel.trim().isEmpty) {
      throw const InspectionException(InspectionError.missingProperty);
    }
    final photos = await getPhotos(reportId);
    if (photos.isEmpty) {
      throw const InspectionException(InspectionError.noPhotos);
    }
    final now = _now();
    for (final photo in photos) {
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

  /// Vuelve a borrador un inventario finalizado que no se ha sincronizado.
  /// Las etiquetas vuelven a calcularse hasta el próximo "Finalizar".
  Future<void> reopenReport(String reportId) => transaction(() async {
    final report = await getReport(reportId);
    if (report == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    if (report.status != InspectionStatus.completed) {
      throw const InspectionException(InspectionError.notCompleted);
    }
    if (report.syncedAt != null) {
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
        updatedAt: Value(now),
      ),
    );
  });

  /// Borra el inventario; secciones y fotos caen en cascada. Los archivos
  /// los borra quien llama.
  Future<void> deleteReport(String reportId) =>
      (delete(inspectionReports)..where((r) => r.id.equals(reportId))).go();

  // ---------------------------------------------------------------------------
  // Fotos
  // ---------------------------------------------------------------------------

  /// Inserta la foto al final de su sección (`position` = máximo + 1).
  Future<void> insertPhoto(
    NewInspectionPhoto photo, {
    int maxPhotos = InspectionConstants.maxPhotosPerReport,
  }) => transaction(() async {
    await _requireDraft(photo.reportId);
    if (await countPhotos(photo.reportId) >= maxPhotos) {
      throw const InspectionException(InspectionError.photoLimit);
    }
    final areaId = photo.areaId ?? (await getAreas(photo.reportId)).first.id;

    final maxPosition = inspectionMediaItems.position.max();
    final current =
        await (selectOnly(inspectionMediaItems)
              ..addColumns([maxPosition])
              ..where(inspectionMediaItems.areaId.equals(areaId)))
            .map((row) => row.read(maxPosition))
            .getSingle();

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
        position: (current ?? 0) + 1,
        capturedAt: photo.capturedAt.toUtc(),
        tzOffsetMinutes: photo.tzOffsetMinutes,
        uploadStatus: const Value(InspectionUploadStatus.local),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _touchReport(photo.reportId, now);
  });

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
    await (update(inspectionMediaItems)..where(
          (m) =>
              m.areaId.equals(media.areaId) &
              m.position.isBiggerThanValue(media.position),
        ))
        .write(
          InspectionMediaItemsCompanion.custom(
            position: inspectionMediaItems.position - const Constant(1),
            updatedAt: Variable(now),
          ),
        );
    await _touchReport(media.reportId, now);
    return media;
  });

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

  Future<void> _touchReport(String reportId, DateTime now) =>
      (update(inspectionReports)..where((r) => r.id.equals(reportId))).write(
        InspectionReportsCompanion(updatedAt: Value(now)),
      );
}
