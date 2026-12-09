import 'apartment.dart';

/// Inmueble elegido para un inventario: de la caché de Wasi o escrito a mano.
class InspectionPropertySelection {
  const InspectionPropertySelection({
    required this.label,
    this.wasiId,
    this.reference,
  });

  /// Inmueble de Wasi. La etiqueta guarda la dirección tal como estaba, por si
  /// después cambia en Wasi; sin dirección, el título. La referencia va aparte.
  factory InspectionPropertySelection.fromApartment(Apartment apartment) {
    final address = apartment.direccion.trim();
    final title = apartment.titulo.trim().isNotEmpty
        ? apartment.titulo.trim()
        : 'Inmueble ${apartment.reference}'.trim();
    return InspectionPropertySelection(
      label: address.isNotEmpty ? address : title,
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
