import '../../core/constants/inspection_constants.dart';

/// Etiquetas de las fotos del inventario (`foto_1`, `cocina_2`, `bano2_1`).
///
/// Mientras el inventario es borrador se calculan a partir del orden; al
/// finalizar se guardan en `inspection_media.label`. Nunca llevan tildes ni ñ:
/// el slug del catálogo ya viene sin ellas.
class InspectionLabel {
  InspectionLabel._();

  /// Prefijo de una sección: `foto` para `general`, el slug para la primera
  /// de su tipo y slug + número para las siguientes (`bano2`).
  static String prefixFor(String areaType, int instanceNumber) {
    final base = areaType == InspectionAreaCatalog.general.slug
        ? InspectionAreaCatalog.generalLabelPrefix
        : areaType;
    return instanceNumber > 1 ? '$base$instanceNumber' : base;
  }

  /// Etiqueta de la foto número [index] (desde 1) de su sección.
  static String of(String areaType, int instanceNumber, int index) =>
      '${prefixFor(areaType, instanceNumber)}_$index';

  /// Etiquetas de [items] por id. La numeración es independiente en cada
  /// sección y sigue el orden de `position`, así que borrar una foto renumera
  /// las siguientes sin dejar huecos.
  static Map<String, String> compute<T>(
    Iterable<T> items, {
    required String Function(T) id,
    required String Function(T) areaKey,
    required int Function(T) position,
    required String Function(T) areaType,
    required int Function(T) instanceNumber,
  }) {
    final byArea = <String, List<T>>{};
    for (final item in items) {
      byArea.putIfAbsent(areaKey(item), () => []).add(item);
    }
    final labels = <String, String>{};
    for (final group in byArea.values) {
      group.sort((a, b) => position(a).compareTo(position(b)));
      for (var i = 0; i < group.length; i++) {
        final item = group[i];
        labels[id(item)] = of(areaType(item), instanceNumber(item), i + 1);
      }
    }
    return labels;
  }
}
