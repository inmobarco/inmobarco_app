/// Firma del inventario: quién firma, por qué no firmó y sus imágenes.
///
/// Los valores (`value`) viajan a la API tal cual: ver
/// `docs/inspections/api_firma.md`.
library;

/// `signer.document_type`.
enum InspectionDocumentType {
  cc('CC', 'Cédula de ciudadanía'),
  ce('CE', 'Cédula de extranjería'),
  pa('PA', 'Pasaporte'),
  ppt('PPT', 'Permiso por Protección Temporal');

  const InspectionDocumentType(this.value, this.label);

  final String value;
  final String label;

  static InspectionDocumentType? fromValue(String? value) {
    for (final t in values) {
      if (t.value == value) return t;
    }
    return null;
  }
}

/// `signer.capacity`: en calidad de qué firma.
enum InspectionSignerCapacity {
  tenant('tenant', 'Arrendatario'),
  legalRepresentative(
    'legal_representative',
    'Representante legal de la empresa arrendataria',
  ),
  authorized('authorized', 'Autorizado por el arrendatario');

  const InspectionSignerCapacity(this.value, this.label);

  final String value;
  final String label;

  /// Solo el representante legal lleva nombre y NIT de la empresa.
  bool get needsCompany => this == legalRepresentative;

  static InspectionSignerCapacity? fromValue(String? value) {
    for (final c in values) {
      if (c.value == value) return c;
    }
    return null;
  }
}

/// `unsigned_reason`: por qué el inventario va sin firma.
enum InspectionUnsignedReason {
  absent('absent', 'No estuvo presente'),
  refused('refused', 'No quiso firmar');

  const InspectionUnsignedReason(this.value, this.label);

  final String value;
  final String label;

  static InspectionUnsignedReason? fromValue(String? value) {
    for (final r in values) {
      if (r.value == value) return r;
    }
    return null;
  }
}

/// Imagen de la firma (`signer.signature` o `signer.photo`). Ambas en JPEG.
enum InspectionSignoffFileRole {
  signature('signature', 'la firma', maxLongSide: 1200, maxBytes: 512 * 1024),
  photo(
    'photo',
    'la foto del firmante',
    maxLongSide: 1024,
    maxBytes: 2 * 1024 * 1024,
  );

  const InspectionSignoffFileRole(
    this.value,
    this.description, {
    required this.maxLongSide,
    required this.maxBytes,
  });

  final String value;

  /// Para los mensajes: "Falta el archivo de la firma".
  final String description;
  final int maxLongSide;
  final int maxBytes;

  static InspectionSignoffFileRole? fromValue(String? value) {
    for (final r in values) {
      if (r.value == value) return r;
    }
    return null;
  }
}

/// Límites de los datos del firmante, iguales a los de la API.
class InspectionSignoffLimits {
  InspectionSignoffLimits._();

  static const int fullNameMin = 3;
  static const int fullNameMax = 150;
  static const int documentMin = 3;
  static const int documentMax = 20;
  static const int phoneDigitsMin = 7;
  static const int phoneDigitsMax = 15;
  static const int companyNameMin = 2;
  static const int companyNameMax = 200;
  static const int unsignedNotesMax = 500;

  /// Subcarpeta de `inspections/{report_id}/` con la firma y la foto del
  /// firmante. Se borra con el resto al entregar.
  static const String dir = 'signoff';
}
