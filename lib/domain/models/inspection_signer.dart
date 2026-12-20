import '../../core/constants/inspection_signoff.dart';

/// Campo del formulario del firmante, para ubicar cada error.
enum InspectionSignerField {
  fullName,
  documentType,
  documentNumber,
  phone,
  capacity,
  companyName,
  companyNit,
}

/// Datos de quien firma, tal como se escriben. [normalized] los deja como se
/// guardan y se envían; [errors] aplica las reglas de la API
/// (`docs/inspections/api_firma.md`, sección 3).
class InspectionSignerInput {
  const InspectionSignerInput({
    required this.fullName,
    required this.documentType,
    required this.documentNumber,
    required this.phone,
    required this.capacity,
    this.companyName,
    this.companyNit,
  });

  final String fullName;
  final InspectionDocumentType? documentType;
  final String documentNumber;
  final String phone;
  final InspectionSignerCapacity? capacity;

  /// Solo con [InspectionSignerCapacity.legalRepresentative].
  final String? companyName;
  final String? companyNit;

  static final _spaces = RegExp(r'\s+');
  static final _documentPattern = RegExp(r'^[A-Z0-9-]+$');
  static final _phonePattern = RegExp(r'^\+?[0-9]+$');
  static final _nitPattern = RegExp(r'^[0-9]{6,10}(-[0-9])?$');

  /// Sin espacios de más; documento sin puntos ni espacios y en mayúsculas;
  /// teléfono sin separadores; empresa solo para el representante legal.
  InspectionSignerInput normalized() {
    final company = capacity?.needsCompany ?? false;
    return InspectionSignerInput(
      fullName: _collapse(fullName),
      documentType: documentType,
      documentNumber: documentNumber
          .replaceAll(RegExp(r'[.\s]'), '')
          .toUpperCase(),
      phone: phone.replaceAll(RegExp(r'[\s().-]'), ''),
      capacity: capacity,
      companyName: company ? _collapse(companyName ?? '') : null,
      companyNit: company
          ? (companyNit ?? '').replaceAll(RegExp(r'[.\s]'), '')
          : null,
    );
  }

  /// Errores por campo, en español; vacío si todo está bien. Valida la
  /// versión [normalized].
  Map<InspectionSignerField, String> errors() {
    final s = normalized();
    final phoneDigits = s.phone.startsWith('+')
        ? s.phone.length - 1
        : s.phone.length;
    return {
      if (s.fullName.length < InspectionSignoffLimits.fullNameMin)
        InspectionSignerField.fullName: 'Escribe el nombre completo.'
      else if (s.fullName.length > InspectionSignoffLimits.fullNameMax)
        InspectionSignerField.fullName:
            'Máximo ${InspectionSignoffLimits.fullNameMax} caracteres.',
      if (s.documentType == null)
        InspectionSignerField.documentType: 'Elige el tipo de documento.',
      if (s.documentNumber.length < InspectionSignoffLimits.documentMin ||
          s.documentNumber.length > InspectionSignoffLimits.documentMax)
        InspectionSignerField.documentNumber:
            'De ${InspectionSignoffLimits.documentMin} a ${InspectionSignoffLimits.documentMax} caracteres.'
      else if (!_documentPattern.hasMatch(s.documentNumber))
        InspectionSignerField.documentNumber: 'Solo letras, números o guiones.',
      if (!_phonePattern.hasMatch(s.phone) ||
          phoneDigits < InspectionSignoffLimits.phoneDigitsMin ||
          phoneDigits > InspectionSignoffLimits.phoneDigitsMax)
        InspectionSignerField.phone:
            'De ${InspectionSignoffLimits.phoneDigitsMin} a ${InspectionSignoffLimits.phoneDigitsMax} dígitos.',
      if (s.capacity == null)
        InspectionSignerField.capacity: 'Elige en calidad de qué firma.',
      if (s.capacity?.needsCompany ?? false) ...{
        if (s.companyName!.length < InspectionSignoffLimits.companyNameMin)
          InspectionSignerField.companyName: 'Escribe el nombre de la empresa.'
        else if (s.companyName!.length > InspectionSignoffLimits.companyNameMax)
          InspectionSignerField.companyName:
              'Máximo ${InspectionSignoffLimits.companyNameMax} caracteres.',
        if (!_nitPattern.hasMatch(s.companyNit!))
          InspectionSignerField.companyNit:
              'De 6 a 10 dígitos, con o sin dígito de verificación '
              '(900123456-7).',
      },
    };
  }

  bool get isValid => errors().isEmpty;

  static String _collapse(String value) =>
      value.trim().replaceAll(_spaces, ' ');
}
