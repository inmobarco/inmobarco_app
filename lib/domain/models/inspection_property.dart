import 'apartment.dart';

/// Inmueble elegido para un inventario: de la caché de Wasi o escrito a mano.
class InspectionPropertySelection {
  const InspectionPropertySelection({
    required this.label,
    this.wasiId,
    this.reference,
  });

  /// Inmueble de Wasi. La etiqueta guarda título y dirección tal como estaban,
  /// por si después cambian en Wasi.
  factory InspectionPropertySelection.fromApartment(Apartment apartment) {
    final title = apartment.titulo.trim().isNotEmpty
        ? apartment.titulo.trim()
        : 'Inmueble ${apartment.reference}'.trim();
    final address = apartment.direccion.trim();
    return InspectionPropertySelection(
      label: address.isEmpty ? title : '$title · $address',
      wasiId: apartment.id.isEmpty ? null : apartment.id,
      reference: apartment.reference.isEmpty ? null : apartment.reference,
    );
  }

  /// Inmueble que no está en Wasi.
  factory InspectionPropertySelection.freeText(String text) =>
      InspectionPropertySelection(label: text.trim());

  final String label;
  final String? wasiId;
  final String? reference;
}
