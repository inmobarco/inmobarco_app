import 'dart:convert';
import 'dart:typed_data';

import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import '../../core/constants/inspection_signoff.dart';
import '../local/app_database.dart';
import '../local/inspection_snapshot.dart';

/// Cuerpo de `PUT /inspections/{report_id}` armado desde Drift, según la
/// sección 3 de `docs/inspections/api_sincronizacion.md` y la 5 de
/// `docs/inspections/api_firma.md`.
///
/// Solo se arma para un inventario finalizado y firmado (o con el motivo
/// por el que no tiene firma): ahí todo elemento tiene estado y toda foto su
/// etiqueta guardada. Si no, lanza [StateError] (es un error de la app, no
/// del asesor).
class InspectionPayload {
  InspectionPayload._(this.reportId, this.json);

  /// Tope del cuerpo que acepta la API (413 si se pasa).
  static const int maxBodyBytes = 512 * 1024;

  factory InspectionPayload.fromSnapshot(InspectionSnapshot snapshot) {
    final report = snapshot.report;
    if (report.status != InspectionStatus.completed ||
        report.completedAt == null) {
      throw StateError('Report ${report.id} is not completed');
    }
    final json = <String, dynamic>{
      'report_type': report.reportType,
      'property_id_wasi': report.propertyIdWasi,
      'property_reference': report.propertyReference,
      'property_label': report.propertyLabel,
      'unit_label': report.unitLabel,
      'contract_number': report.contractNumber,
      'general_notes': report.generalNotes,
      'device_created_at': _date(report.createdAt),
      'device_completed_at': _date(report.completedAt!),
      'checklist_version': report.checklistVersion,
      for (final field in InspectionAccessField.values)
        field.value: snapshot.accessCount(field),
      'access_notes': report.accessNotes,
      for (final service in InspectionService.values)
        service.value: snapshot.hasService(service),
      'areas': [
        // La API pide posiciones de 0 en adelante sin repetir: se envía el
        // orden de pantalla, no el número guardado.
        for (final (index, area) in snapshot.areas.indexed)
          {
            'id': area.id,
            'area_type': area.areaType,
            'instance_number': area.instanceNumber,
            'display_name': area.displayName,
            'position': index,
            'is_required': area.isRequired,
            'notes': area.notes,
            'items': [
              for (final item in snapshot.itemsOf(area.id))
                {
                  'id': item.id,
                  'item_slug': item.itemSlug,
                  'position': item.position,
                  'condition':
                      item.condition ??
                      (throw StateError('Item ${item.id} has no condition')),
                  'notes': item.notes,
                },
            ],
          },
      ],
      'media': [for (final photo in snapshot.photos) _media(photo)],
      ..._signoff(snapshot),
    };
    return InspectionPayload._(report.id, json);
  }

  final String reportId;
  final Map<String, dynamic> json;

  /// Ids de las fotos, en el orden del inventario.
  List<String> get mediaIds => [
    for (final media in json['media'] as List) (media as Map)['id'] as String,
  ];

  /// Ids de la firma y la foto del firmante (vacío sin firma).
  List<String> get signoffFileIds {
    final signer = json['signer'] as Map<String, dynamic>?;
    if (signer == null) return const [];
    return [
      for (final key in ['signature', 'photo'])
        if (signer[key] case {'id': final String id}) id,
    ];
  }

  /// El cuerpo en UTF-8, tal como viaja.
  Uint8List encode() => utf8.encode(jsonEncode(json));

  /// Cabe en [maxBodyBytes]. Con 150 fotos y 50 secciones sobra espacio;
  /// solo textos muy largos lo acercan.
  bool get fitsLimit => encode().length <= maxBodyBytes;

  static Map<String, dynamic> _media(InspectionPhoto photo) {
    final media = photo.media;
    final label = media.label;
    if (label == null || label != photo.label) {
      throw StateError('Photo ${media.id} has no saved label');
    }
    return {
      'id': media.id,
      'area_id': photo.area.id,
      'kind': media.kind,
      'mime': media.mime,
      'width': media.width,
      'height': media.height,
      'size_bytes': media.sizeBytes,
      'sha256': media.sha256,
      'position': media.position,
      'label': label,
      'caption': media.caption,
      'captured_at': _date(media.capturedAt),
      'tz_offset_minutes': media.tzOffsetMinutes,
      'latitude': media.latitude,
      'longitude': media.longitude,
      'accuracy_m': media.accuracyM,
      'item_id': media.itemId,
      'shot_slot': media.shotSlot,
    };
  }

  /// `signer` con su firma, o el motivo por el que no tiene. Con firmante no
  /// va `unsigned_notes`: la API responde 422 si vienen los dos.
  static Map<String, dynamic> _signoff(InspectionSnapshot snapshot) {
    final signoff = snapshot.signoff;
    if (signoff == null) {
      throw StateError('Report ${snapshot.report.id} is not signed off');
    }
    if (signoff.fullName == null) {
      return {
        'signer': null,
        'unsigned_reason': signoff.unsignedReason,
        'unsigned_notes': signoff.unsignedNotes,
      };
    }
    final signature = snapshot.signoffFile(InspectionSignoffFileRole.signature);
    if (signature == null) {
      throw StateError('Report ${snapshot.report.id} has no signature file');
    }
    final photo = snapshot.signoffFile(InspectionSignoffFileRole.photo);
    return {
      'signer': {
        'full_name': signoff.fullName,
        'document_type': signoff.documentType,
        'document_number': signoff.documentNumber,
        'phone': signoff.phone,
        'capacity': signoff.capacity,
        'company_name': signoff.companyName,
        'company_nit': signoff.companyNit,
        'signed_at': _date(signoff.signedAt!),
        'tz_offset_minutes': signoff.tzOffsetMinutes,
        'latitude': signoff.latitude,
        'longitude': signoff.longitude,
        'accuracy_m': signoff.accuracyM,
        'consent_version': signoff.consentVersion,
        'signature': _file(signature),
        'photo': photo == null ? null : _file(photo),
      },
      'unsigned_reason': null,
    };
  }

  static Map<String, dynamic> _file(InspectionSignoffFile file) => {
    'id': file.id,
    'mime': file.mime,
    'width': file.width,
    'height': file.height,
    'size_bytes': file.sizeBytes,
    'sha256': file.sha256,
  };

  /// ISO 8601 en UTC, con la `Z`: la API rechaza fechas sin zona.
  static String _date(DateTime date) => date.toUtc().toIso8601String();
}
