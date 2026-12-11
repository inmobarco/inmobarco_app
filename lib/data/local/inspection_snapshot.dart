import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import 'app_database.dart';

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

/// Todo un inventario leído en una sola transacción: lo que necesitan el
/// editor y el validador.
class InspectionSnapshot {
  InspectionSnapshot({
    required this.report,
    required this.areas,
    required this.items,
    required this.meters,
    required this.photos,
  });

  final InspectionReport report;

  /// En orden de pantalla.
  final List<InspectionArea> areas;

  /// Por sección y posición.
  final List<InspectionItem> items;

  /// En el orden de [InspectionMeterService].
  final List<InspectionMeter> meters;

  /// Por sección y posición, con su etiqueta.
  final List<InspectionPhoto> photos;

  bool get isDraft => report.status == InspectionStatus.draft;

  InspectionArea? get generalArea {
    for (final area in areas) {
      if (area.areaType == InspectionAreaCatalog.general.slug) return area;
    }
    return null;
  }

  List<InspectionItem> itemsOf(String areaId) => [
    for (final item in items)
      if (item.areaId == areaId) item,
  ];

  List<InspectionPhoto> photosOf(String areaId) => [
    for (final photo in photos)
      if (photo.area.id == areaId) photo,
  ];

  /// Fotos libres de la sección: sin elemento, contador ni toma.
  List<InspectionPhoto> freePhotosOf(String areaId) => [
    for (final photo in photos)
      if (photo.area.id == areaId &&
          photo.media.itemId == null &&
          photo.media.meterId == null &&
          photo.media.shotSlot == null)
        photo,
  ];

  List<InspectionPhoto> photosOfItem(String itemId) => [
    for (final photo in photos)
      if (photo.media.itemId == itemId) photo,
  ];

  List<InspectionPhoto> photosOfMeter(String meterId) => [
    for (final photo in photos)
      if (photo.media.meterId == meterId) photo,
  ];

  InspectionPhoto? shotPhoto(String areaId, InspectionShotSlot slot) {
    for (final photo in photos) {
      if (photo.area.id == areaId && photo.media.shotSlot == slot.value) {
        return photo;
      }
    }
    return null;
  }

  InspectionMeter? meterFor(InspectionMeterService service) {
    for (final meter in meters) {
      if (meter.service == service.value) return meter;
    }
    return null;
  }

  int? accessCount(InspectionAccessField field) => switch (field) {
    InspectionAccessField.keys => report.keysCount,
    InspectionAccessField.remotes => report.remotesCount,
    InspectionAccessField.cards => report.cardsCount,
  };

  InspectionValidation validate() => InspectionValidation.of(this);
}

/// Qué falta para finalizar.
enum InspectionIssueKind {
  missingProperty,
  missingReportType,
  generalMissing,

  /// Sección obligatoria sin ninguna foto.
  requiredAreaEmpty,
  shotMissing,
  itemUnchecked,

  /// Regular o Malo sin nota de [InspectionLimits.minDefectNoteLength].
  itemNoteMissing,

  /// Regular o Malo sin foto ligada.
  itemPhotoMissing,
  accessCountMissing,
  meterReadingMissing,
  meterPhotoMissing,
}

/// Algo que falta, con dónde está: [areaId] null es el encabezado del
/// inventario.
class InspectionIssue {
  const InspectionIssue(
    this.kind, {
    this.areaId,
    this.itemId,
    this.meterService,
    this.shotSlot,
    this.accessField,
  });

  final InspectionIssueKind kind;
  final String? areaId;
  final String? itemId;
  final InspectionMeterService? meterService;
  final InspectionShotSlot? shotSlot;
  final InspectionAccessField? accessField;

  @override
  String toString() =>
      'InspectionIssue(${kind.name}'
      '${areaId == null ? '' : ', area: $areaId'}'
      '${itemId == null ? '' : ', item: $itemId'}'
      '${meterService == null ? '' : ', meter: ${meterService!.value}'}'
      '${shotSlot == null ? '' : ', slot: ${shotSlot!.value}'}'
      '${accessField == null ? '' : ', access: ${accessField!.value}'})';
}

/// Avance de una sección.
class InspectionAreaProgress {
  const InspectionAreaProgress({
    required this.itemsReviewed,
    required this.itemsTotal,
    required this.defects,
    required this.shotsTaken,
    required this.shotsTotal,
    required this.issueCount,
  });

  final int itemsReviewed;
  final int itemsTotal;

  /// Elementos en Regular o Malo.
  final int defects;
  final int shotsTaken;
  final int shotsTotal;
  final int issueCount;

  bool get isComplete => issueCount == 0;
}

/// Reglas de "Finalizar" (etapa 2.5) sobre un [InspectionSnapshot]. No toca
/// la base: la pantalla la usa para mostrar el avance y el DAO para bloquear.
class InspectionValidation {
  InspectionValidation._(this.snapshot, this.issues, this.progress);

  factory InspectionValidation.of(InspectionSnapshot snapshot) {
    final report = snapshot.report;
    final checklist = report.checklistVersion >= 1;
    final issues = <InspectionIssue>[];

    if (report.propertyLabel.trim().isEmpty) {
      issues.add(const InspectionIssue(InspectionIssueKind.missingProperty));
    }
    if (InspectionReportType.fromValue(report.reportType) == null) {
      issues.add(const InspectionIssue(InspectionIssueKind.missingReportType));
    }
    final general = snapshot.generalArea;
    if (checklist && general == null) {
      issues.add(const InspectionIssue(InspectionIssueKind.generalMissing));
    }

    final progress = <String, InspectionAreaProgress>{};
    for (final area in snapshot.areas) {
      final areaIssues = <InspectionIssue>[];
      final items = snapshot.itemsOf(area.id);
      final slots = checklist
          ? InspectionChecklist.shotSlotsFor(area.areaType)
          : const <InspectionShotSlot>[];
      var shotsTaken = 0;
      var reviewed = 0;
      var defects = 0;

      if (checklist) {
        for (final slot in slots) {
          if (snapshot.shotPhoto(area.id, slot) != null) {
            shotsTaken++;
          } else {
            areaIssues.add(
              InspectionIssue(
                InspectionIssueKind.shotMissing,
                areaId: area.id,
                shotSlot: slot,
              ),
            );
          }
        }
        for (final item in items) {
          final condition = InspectionCondition.fromValue(item.condition);
          if (condition == null) {
            areaIssues.add(
              InspectionIssue(
                InspectionIssueKind.itemUnchecked,
                areaId: area.id,
                itemId: item.id,
              ),
            );
            continue;
          }
          reviewed++;
          if (!condition.needsEvidence) continue;
          defects++;
          if (item.notes.trim().length < InspectionLimits.minDefectNoteLength) {
            areaIssues.add(
              InspectionIssue(
                InspectionIssueKind.itemNoteMissing,
                areaId: area.id,
                itemId: item.id,
              ),
            );
          }
          if (snapshot.photosOfItem(item.id).isEmpty) {
            areaIssues.add(
              InspectionIssue(
                InspectionIssueKind.itemPhotoMissing,
                areaId: area.id,
                itemId: item.id,
              ),
            );
          }
        }
        if (area.id == general?.id) {
          areaIssues.addAll(_generalIssues(snapshot, area.id));
        }
      }

      // Si ya falta una foto concreta (toma, elemento o contador), pedir
      // "una foto" en la sección sobra.
      final asksForPhoto = areaIssues.any(
        (i) =>
            i.kind == InspectionIssueKind.shotMissing ||
            i.kind == InspectionIssueKind.itemPhotoMissing ||
            i.kind == InspectionIssueKind.meterPhotoMissing,
      );
      if (area.isRequired &&
          !asksForPhoto &&
          snapshot.photosOf(area.id).isEmpty) {
        areaIssues.add(
          InspectionIssue(
            InspectionIssueKind.requiredAreaEmpty,
            areaId: area.id,
          ),
        );
      }

      progress[area.id] = InspectionAreaProgress(
        itemsReviewed: reviewed,
        itemsTotal: items.length,
        defects: defects,
        shotsTaken: shotsTaken,
        shotsTotal: slots.length,
        issueCount: areaIssues.length,
      );
      issues.addAll(areaIssues);
    }
    return InspectionValidation._(
      snapshot,
      List.unmodifiable(issues),
      progress,
    );
  }

  static List<InspectionIssue> _generalIssues(
    InspectionSnapshot snapshot,
    String areaId,
  ) => [
    for (final field in InspectionAccessField.values)
      if (snapshot.accessCount(field) == null)
        InspectionIssue(
          InspectionIssueKind.accessCountMissing,
          areaId: areaId,
          accessField: field,
        ),
    for (final service in InspectionMeterService.values)
      ..._meterIssues(snapshot, areaId, service),
  ];

  static List<InspectionIssue> _meterIssues(
    InspectionSnapshot snapshot,
    String areaId,
    InspectionMeterService service,
  ) {
    final meter = snapshot.meterFor(service);
    if (meter != null && meter.notPresent && service.canBeAbsent) {
      return const [];
    }
    return [
      if (meter?.reading == null)
        InspectionIssue(
          InspectionIssueKind.meterReadingMissing,
          areaId: areaId,
          meterService: service,
        ),
      if (meter == null || snapshot.photosOfMeter(meter.id).isEmpty)
        InspectionIssue(
          InspectionIssueKind.meterPhotoMissing,
          areaId: areaId,
          meterService: service,
        ),
    ];
  }

  final InspectionSnapshot snapshot;

  /// En orden: encabezado y luego secciones en orden de pantalla.
  final List<InspectionIssue> issues;

  /// Por id de sección.
  final Map<String, InspectionAreaProgress> progress;

  bool get isComplete => issues.isEmpty;

  /// Elementos revisados y total, sumando todas las secciones.
  int get itemsReviewed =>
      progress.values.fold(0, (sum, p) => sum + p.itemsReviewed);
  int get itemsTotal => progress.values.fold(0, (sum, p) => sum + p.itemsTotal);

  /// Secciones sin nada pendiente.
  int get areasComplete => progress.values.where((p) => p.isComplete).length;

  List<InspectionIssue> issuesOf(String areaId) => [
    for (final issue in issues)
      if (issue.areaId == areaId) issue,
  ];

  /// Primera sección, en orden de pantalla, a la que le falta algo. Null si
  /// solo falta algo del encabezado o no falta nada.
  String? get firstIncompleteAreaId {
    for (final area in snapshot.areas) {
      if (!(progress[area.id]?.isComplete ?? true)) return area.id;
    }
    return null;
  }

  /// Lo que falta, una línea por tema del encabezado y una por sección.
  List<String> summary() {
    final lines = <String>[];
    for (final issue in issues) {
      if (issue.areaId != null) continue;
      lines.add(switch (issue.kind) {
        InspectionIssueKind.missingProperty => 'Elige el inmueble.',
        InspectionIssueKind.missingReportType => 'Elige el tipo de diligencia.',
        InspectionIssueKind.generalMissing => 'Falta la sección General.',
        _ => 'Falta información del inventario.',
      });
    }
    for (final area in snapshot.areas) {
      final parts = missingIn(area.id);
      if (parts.isNotEmpty) {
        lines.add('${area.displayName}: ${parts.join(', ')}.');
      }
    }
    return lines;
  }

  /// Lo que falta en la sección, en frases cortas ("1 daño sin foto").
  List<String> missingIn(String areaId) {
    final areaIssues = issuesOf(areaId);
    int count(InspectionIssueKind kind) =>
        areaIssues.where((i) => i.kind == kind).length;
    String plural(int n, String one, String many) => n == 1 ? one : many;

    final parts = <String>[];
    final shots = count(InspectionIssueKind.shotMissing);
    if (shots > 0) {
      parts.add(
        plural(shots, 'falta 1 toma guiada', 'faltan $shots tomas guiadas'),
      );
    }
    final unchecked = count(InspectionIssueKind.itemUnchecked);
    if (unchecked > 0) {
      parts.add(
        plural(
          unchecked,
          '1 elemento sin revisar',
          '$unchecked elementos sin revisar',
        ),
      );
    }
    final notes = count(InspectionIssueKind.itemNoteMissing);
    if (notes > 0) {
      parts.add(plural(notes, '1 daño sin nota', '$notes daños sin nota'));
    }
    final itemPhotos = count(InspectionIssueKind.itemPhotoMissing);
    if (itemPhotos > 0) {
      parts.add(
        plural(itemPhotos, '1 daño sin foto', '$itemPhotos daños sin foto'),
      );
    }
    final access = [
      for (final i in areaIssues)
        if (i.kind == InspectionIssueKind.accessCountMissing)
          i.accessField!.label.toLowerCase(),
    ];
    if (access.isNotEmpty) parts.add('sin contar: ${access.join(', ')}');
    for (final i in areaIssues) {
      final service = i.meterService?.label.toLowerCase();
      if (i.kind == InspectionIssueKind.meterReadingMissing) {
        parts.add('falta la lectura de $service');
      } else if (i.kind == InspectionIssueKind.meterPhotoMissing) {
        parts.add('falta la foto del contador de $service');
      }
    }
    if (count(InspectionIssueKind.requiredAreaEmpty) > 0) {
      parts.add('falta al menos una foto');
    }
    return parts;
  }
}
