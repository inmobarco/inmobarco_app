import 'dart:math' as math;

/// Formato y calidad de las fotos del inventario.
///
/// La foto se toma sin redimensionar y se comprime una sola vez con estos
/// valores: comprimir dos veces (picker + plugin) pierde calidad.
class InspectionMediaSpec {
  InspectionMediaSpec._();

  static const String mime = 'image/jpeg';
  static const String extension = 'jpg';

  /// Lado largo máximo, sea la foto vertical u horizontal.
  static const int maxLongSide = 2048;
  static const int quality = 80;

  /// Tamaño final de una foto de [width] × [height]: el lado largo queda en
  /// [maxLongSide] o menos, sin agrandar fotos pequeñas.
  static ({int width, int height}) targetSize(int width, int height) {
    final longSide = math.max(width, height);
    if (longSide <= maxLongSide) return (width: width, height: height);
    final scale = maxLongSide / longSide;
    return (
      width: math.min(maxLongSide, (width * scale).round()),
      height: math.min(maxLongSide, (height * scale).round()),
    );
  }

  /// Valor para `minWidth` y `minHeight` de `flutter_image_compress`.
  ///
  /// El plugin (Android) escala por `max(1, min(w / minWidth, h / minHeight))`
  /// sobre el bitmap **sin rotar**, así que pasar 2048 en ambos deja el lado
  /// corto en 2048 y el largo por encima. Con el lado corto objetivo en ambos
  /// parámetros, el `min` siempre toma el lado corto y el largo queda en
  /// [maxLongSide], sin importar si el sensor guardó la foto rotada.
  ///
  /// [longSideLimit] cambia el tope (la foto del firmante usa 1024).
  static int compressMinSide(
    int width,
    int height, {
    int longSideLimit = maxLongSide,
  }) {
    final longSide = math.max(width, height);
    final shortSide = math.min(width, height);
    if (longSide <= longSideLimit) return shortSide;
    return math.max(1, (shortSide * longSideLimit / longSide).floor());
  }

  /// `inSampleSize` del plugin: decodifica a 1/2, 1/4… cuando la foto es tan
  /// grande que se puede reducir y aún quedar por encima de [maxLongSide].
  /// Evita cargar en memoria el bitmap completo de cámaras de 50 MP.
  static int compressSampleSize(
    int width,
    int height, {
    int longSideLimit = maxLongSide,
  }) {
    final longSide = math.max(width, height);
    var sample = 1;
    while (longSide ~/ (sample * 2) >= longSideLimit) {
      sample *= 2;
    }
    return sample;
  }
}

/// Reglas generales del inventario.
class InspectionConstants {
  InspectionConstants._();

  /// Fotos por inventario, sumando todas sus secciones (sin la firma ni la
  /// foto del firmante).
  static const int maxPhotosPerReport = 150;

  /// Carpeta, dentro de los documentos de la app, donde viven las fotos:
  /// `inspections/{report_id}/{media_id}.jpg`.
  static const String mediaRootDir = 'inspections';

  /// Subcarpeta de `inspections/{report_id}/` con las fotos recién tomadas
  /// que aún no se comprimen. Sobreviven a un cierre forzado de la app.
  static const String incomingDir = 'incoming';

  /// Espacio libre mínimo para empezar un inventario: 150 fotos ocupan unos
  /// 45–105 MB, más el original de cada una mientras se comprime.
  static const int minFreeBytesToStart = 200 * 1024 * 1024;

  /// Espacio libre mínimo para tomar una foto: el original de la cámara pesa
  /// hasta ~10 MB y convive un momento con su versión comprimida.
  static const int minFreeBytesPerPhoto = 30 * 1024 * 1024;
}

/// Tipo de diligencia (`inspection_reports.report_type`). Lo elige el asesor
/// al crear el inventario.
///
/// La API también acepta `periodic`, que la app aún no ofrece.
enum InspectionReportType {
  moveIn('move_in', 'Entrega al arrendatario'),
  moveOut('move_out', 'Recepción del inmueble');

  const InspectionReportType(this.value, this.label);

  final String value;
  final String label;

  static InspectionReportType? fromValue(String? value) {
    for (final t in values) {
      if (t.value == value) return t;
    }
    return null;
  }
}

/// Valores de `inspection_reports.status`.
class InspectionStatus {
  InspectionStatus._();
  static const String draft = 'draft';
  static const String completed = 'completed';
}

/// Valores de `inspection_media.kind`.
class InspectionMediaKind {
  InspectionMediaKind._();
  static const String photo = 'photo';
}

/// Valores de `inspection_media.upload_status`.
class InspectionUploadStatus {
  InspectionUploadStatus._();

  /// El servidor no la tiene (o la pide otra vez).
  static const String local = 'local';

  /// El servidor la confirmó en R2.
  static const String confirmed = 'confirmed';
}

/// Valores de `inspection_reports.sync_status`: dónde va el envío de un
/// inventario a la API.
class InspectionSyncStatus {
  InspectionSyncStatus._();

  /// No se ha pedido enviarlo: borrador, recién finalizado, reabierto, o
  /// sacado de la cola por un error que reintentar no arregla.
  static const String local = 'local';

  /// El asesor tocó "Enviar" y el servidor todavía no lo tiene.
  static const String queued = 'queued';

  /// El servidor recibió el `PUT` y faltan fotos o el `submit`.
  static const String receiving = 'receiving';

  /// Entregado: ya no se puede cambiar.
  static const String submitted = 'submitted';

  /// La oficina lo dio de baja o lo eliminó: no se sincroniza más.
  static const String withdrawn = 'withdrawn';

  /// Ya no se envía: entregado o dado de baja.
  static bool isFinal(String status) =>
      status == submitted || status == withdrawn;

  /// En cola de envío: pedido y sin entregar.
  static bool isPending(String status) =>
      status == queued || status == receiving;
}

/// Una sección del catálogo.
class InspectionAreaType {
  const InspectionAreaType({
    required this.slug,
    required this.name,
    this.isRequired = false,
  });

  /// Sin tildes ni ñ: va en las etiquetas de las fotos.
  final String slug;

  /// Nombre visible, con tildes.
  final String name;

  /// Todo inventario nuevo trae una sección de este tipo, que no se puede
  /// eliminar. Las que se agreguen después del mismo tipo son opcionales.
  final bool isRequired;

  /// Nombre de la sección número [instanceNumber] de este tipo: "Baño",
  /// "Baño 2", "Baño 3"…
  String displayNameFor(int instanceNumber) =>
      instanceNumber > 1 ? '$name $instanceNumber' : name;
}

/// Catálogo de secciones. Los slugs coinciden con `inspection.area_type` del
/// servidor.
class InspectionAreaCatalog {
  InspectionAreaCatalog._();

  /// Entrada, llaves y servicios. Va primero en todo inventario y no se
  /// agrega otra. Sus fotos se etiquetan `foto_N`.
  static const general = InspectionAreaType(
    slug: 'general',
    name: 'General',
    isRequired: true,
  );

  /// Prefijo de etiqueta de la sección `general`.
  static const String generalLabelPrefix = 'foto';

  /// Secciones que el asesor puede agregar (todas menos [general]).
  static const List<InspectionAreaType> sections = [
    InspectionAreaType(slug: 'cocina', name: 'Cocina', isRequired: true),
    InspectionAreaType(slug: 'bano', name: 'Baño', isRequired: true),
    InspectionAreaType(slug: 'sala', name: 'Sala', isRequired: true),
    InspectionAreaType(slug: 'habitacion', name: 'Habitación'),
    InspectionAreaType(slug: 'util', name: 'Útil'),
    InspectionAreaType(slug: 'parqueadero', name: 'Parqueadero'),
    InspectionAreaType(slug: 'balcon', name: 'Balcón'),
    InspectionAreaType(slug: 'lavadero', name: 'Lavadero'),
    InspectionAreaType(slug: 'estudio', name: 'Estudio'),
  ];

  /// Secciones con las que se crea un inventario nuevo, en este orden:
  /// General, Cocina, Baño, Sala.
  static List<InspectionAreaType> get requiredSections => [
    general,
    for (final s in sections)
      if (s.isRequired) s,
  ];

  /// Tipo agregable con ese slug, o null (`general` no está: no se agrega).
  static InspectionAreaType? find(String slug) {
    for (final s in sections) {
      if (s.slug == slug) return s;
    }
    return null;
  }
}
