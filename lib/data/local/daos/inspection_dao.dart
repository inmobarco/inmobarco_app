import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/inspection_checklist.dart';
import '../../../core/constants/inspection_constants.dart';
import '../../../domain/models/inspection_label.dart';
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
  });

  final InspectionReport report;
  final int photoCount;

  /// Lo que ocupan sus fotos en el teléfono.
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
    this.meterId,
    this.shotSlot,
  });

  final String id;
  final String reportId;

  /// Null: la sección del elemento, General si es de un contador, o la
  /// primera del inventario.
  final String? areaId;

  /// A lo sumo uno de [itemId], [meterId] y [shotSlot].
  final String? itemId;
  final String? meterId;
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
    InspectionMeters,
    InspectionMediaItems,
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
    final query =
        select(inspectionReports).join([
            leftOuterJoin(
              inspectionMediaItems,
              inspectionMediaItems.reportId.equalsExp(inspectionReports.id),
              useColumns: false,
            ),
          ])
          ..addColumns([photoCount, sizeBytes])
          ..where(inspectionReports.advisorId.equals(advisorId))
          ..groupBy([inspectionReports.id])
          ..orderBy([OrderingTerm.desc(inspectionReports.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          InspectionReportSummary(
            report: row.readTable(inspectionReports),
            photoCount: row.read(photoCount) ?? 0,
            sizeBytes: row.read(sizeBytes) ?? 0,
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

  /// Contadores en el orden de [InspectionMeterService].
  Future<List<InspectionMeter>> getMeters(String reportId) async {
    final meters = await (select(
      inspectionMeters,
    )..where((m) => m.reportId.equals(reportId))).get();
    int order(InspectionMeter m) =>
        InspectionMeterService.fromValue(m.service)?.index ?? 99;
    return meters..sort((a, b) => order(a).compareTo(order(b)));
  }

  /// Todo el inventario, leído en una transacción. Null si no existe.
  Future<InspectionSnapshot?> getSnapshot(String reportId) =>
      transaction(() async {
        final report = await getReport(reportId);
        if (report == null) return null;
        return InspectionSnapshot(
          report: report,
          areas: await getAreas(reportId),
          items: await getItems(reportId),
          meters: await getMeters(reportId),
          photos: await getPhotos(reportId),
        );
      });

  /// [getSnapshot] cada vez que cambia cualquier tabla del inventario.
  Stream<InspectionSnapshot?> watchSnapshot(String reportId) => customSelect(
    'SELECT 1',
    readsFrom: {
      inspectionReports,
      inspectionAreas,
      inspectionItems,
      inspectionMeters,
      inspectionMediaItems,
    },
  ).watch().asyncMap((_) => getSnapshot(reportId));

  // ---------------------------------------------------------------------------
  // Inventario
  // ---------------------------------------------------------------------------

  /// Crea un borrador con las secciones obligatorias (General, Cocina, Baño,
  /// Sala), sus elementos del checklist sin estado y los tres contadores, en
  /// una sola transacción. Retorna el id del inventario.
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
      await _insertMeters(reportId, const {}, now);
      return reportId;
    });
  }

  /// Completa un borrador con lo que le falte del checklist actual: la
  /// sección General (primera), los elementos de cada sección y los
  /// contadores. No cambia lo que ya existe; no hace nada si el inventario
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
    await _insertMeters(reportId, {
      for (final m in await getMeters(reportId)) m.service,
    }, now);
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

  Future<void> _insertMeters(
    String reportId,
    Set<String> skip,
    DateTime now,
  ) async {
    for (final service in InspectionMeterService.values) {
      if (skip.contains(service.value)) continue;
      await into(inspectionMeters).insert(
        InspectionMetersCompanion.insert(
          id: _newId(),
          reportId: reportId,
          service: service.value,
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
    await ensureChecklist(reportId);
  });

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

  /// Sin espacios a los lados; vacío = null.
  Future<void> updateMeterNumber(String meterId, String? meterNumber) {
    final value = meterNumber?.trim();
    return _updateMeterDraft(
      meterId,
      InspectionMetersCompanion(
        meterNumber: Value(value == null || value.isEmpty ? null : value),
      ),
    );
  }

  /// [reading] null = sin lectura. Debe cumplir
  /// [InspectionLimits.isValidReading].
  Future<void> updateMeterReading(String meterId, double? reading) {
    if (reading != null && !InspectionLimits.isValidReading(reading)) {
      throw ArgumentError.value(reading, 'reading', 'is not a valid reading');
    }
    return _updateMeterDraft(
      meterId,
      InspectionMetersCompanion(reading: Value(reading)),
    );
  }

  /// "No tiene" (solo gas). Al marcarlo se borra la lectura; las fotos
  /// ligadas quedan y se pueden borrar aparte.
  Future<void> setMeterNotPresent(String meterId, bool notPresent) =>
      _updateMeterDraft(
        meterId,
        InspectionMetersCompanion(
          notPresent: Value(notPresent),
          reading: notPresent ? const Value(null) : const Value.absent(),
        ),
        check: (meter) {
          final service = InspectionMeterService.fromValue(meter.service);
          if (notPresent && !(service?.canBeAbsent ?? false)) {
            throw ArgumentError.value(
              meter.service,
              'service',
              'cannot be marked as not present',
            );
          }
        },
      );

  Future<void> _updateMeterDraft(
    String meterId,
    InspectionMetersCompanion changes, {
    void Function(InspectionMeter meter)? check,
  }) => transaction(() async {
    final meter = await _requireMeter(meterId);
    check?.call(meter);
    await _requireDraft(meter.reportId);
    final now = _now();
    await (update(inspectionMeters)..where((m) => m.id.equals(meterId))).write(
      changes.copyWith(updatedAt: Value(now)),
    );
    await _touchReport(meter.reportId, now);
  });

  // ---------------------------------------------------------------------------
  // Fotos
  // ---------------------------------------------------------------------------

  /// Inserta la foto al final de su sección (`position` = máximo + 1),
  /// ligada a lo sumo a un elemento, un contador o una toma guiada.
  ///
  /// La foto de un elemento va en la sección del elemento y la de un
  /// contador en General. Si el elemento, el contador o la sección ya no
  /// existen lanza [InspectionError.notFound]; si la toma ya tiene foto,
  /// [InspectionError.shotTaken].
  Future<void> insertPhoto(
    NewInspectionPhoto photo, {
    int maxPhotos = InspectionConstants.maxPhotosPerReport,
  }) {
    final links = [
      photo.itemId,
      photo.meterId,
      photo.shotSlot,
    ].where((l) => l != null).length;
    if (links > 1) {
      throw ArgumentError('A photo links to one item, meter or shot at most');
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
    } else if (photo.meterId != null) {
      final meter = await _requireMeter(photo.meterId!);
      final general = (await getAreas(
        photo.reportId,
      )).where((a) => a.areaType == InspectionAreaCatalog.general.slug);
      if (meter.reportId != photo.reportId || general.isEmpty) {
        throw const InspectionException(InspectionError.notFound);
      }
      if (areaId != null && areaId != general.first.id) {
        throw ArgumentError.value(
          areaId,
          'areaId',
          'meter photos go to general',
        );
      }
      areaId = general.first.id;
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
        meterId: Value(photo.meterId),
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

  Future<InspectionMeter> _requireMeter(String meterId) async {
    final meter = await (select(
      inspectionMeters,
    )..where((m) => m.id.equals(meterId))).getSingleOrNull();
    if (meter == null) {
      throw const InspectionException(InspectionError.notFound);
    }
    return meter;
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
