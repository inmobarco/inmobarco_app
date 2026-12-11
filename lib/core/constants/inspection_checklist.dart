/// Checklist por sección del inventario (etapa 2.5): elementos con estado,
/// tomas guiadas y contadores.
///
/// Los slugs viajan al servidor (`inspection.report_item`): nunca se
/// renombran ni se reutilizan. Para retirar o agregar elementos se sube
/// [kChecklistVersion] y se deja el catálogo anterior como estaba.
library;

/// Versión del catálogo con la que se crean los inventarios. Cada inventario
/// guarda la suya en `checklist_version` (la API toma 0 como "sin checklist";
/// la app no tiene inventarios así).
const int kChecklistVersion = 1;

/// Estado de un elemento (`inspection_items.condition`). Null = sin revisar.
enum InspectionCondition {
  good('good', 'B', 'Bueno'),
  fair('fair', 'R', 'Regular'),
  poor('poor', 'M', 'Malo'),
  na('na', 'N/A', 'No aplica');

  const InspectionCondition(this.value, this.short, this.label);

  /// Valor guardado en la base y enviado a la API.
  final String value;

  /// Texto del botón.
  final String short;
  final String label;

  /// Regular y Malo exigen nota y foto.
  bool get needsEvidence => this == fair || this == poor;

  static InspectionCondition? fromValue(String? value) {
    for (final c in values) {
      if (c.value == value) return c;
    }
    return null;
  }
}

/// Un elemento del catálogo.
class InspectionChecklistItem {
  const InspectionChecklistItem(this.slug, this.name);

  /// Cumple `^[a-z][a-z0-9_]*$` (lo valida la API).
  final String slug;

  /// Nombre en pantalla.
  final String name;
}

/// Toma guiada de una sección (`inspection_media.shot_slot`).
enum InspectionShotSlot {
  panoDoor(
    'pano_door',
    'Panorámica desde la puerta',
    'Desde la puerta, mostrando piso, paredes y techo',
  ),
  panoOpposite(
    'pano_opposite',
    'Panorámica opuesta',
    'Desde la esquina opuesta, mirando hacia la puerta',
  );

  const InspectionShotSlot(this.value, this.title, this.instruction);

  final String value;
  final String title;
  final String instruction;

  static InspectionShotSlot? fromValue(String? value) {
    for (final s in values) {
      if (s.value == value) return s;
    }
    return null;
  }
}

/// Servicio de un contador (`inspection_meters.service`), en el orden de
/// pantalla.
enum InspectionMeterService {
  energy('energy', 'Energía'),
  water('water', 'Agua'),
  gas('gas', 'Gas');

  const InspectionMeterService(this.value, this.label);

  final String value;
  final String label;

  /// Solo el gas puede marcarse "No tiene".
  bool get canBeAbsent => this == gas;

  static InspectionMeterService? fromValue(String? value) {
    for (final s in values) {
      if (s.value == value) return s;
    }
    return null;
  }
}

/// Conteo de accesos entregados, en `inspection_reports`.
enum InspectionAccessField {
  keys('keys_count', 'Llaves'),
  remotes('remotes_count', 'Controles remotos'),
  cards('cards_count', 'Tarjetas o tags');

  const InspectionAccessField(this.value, this.label);

  /// Nombre de la columna y del campo de la API.
  final String value;
  final String label;
}

/// Catálogo de la versión 1. El orden de cada lista es el de pantalla.
class InspectionChecklist {
  InspectionChecklist._();

  static const _puerta = InspectionChecklistItem(
    'puerta',
    'Puerta y cerradura',
  );
  static const _pisos = InspectionChecklistItem('pisos', 'Pisos y zócalos');
  static const _paredes = InspectionChecklistItem(
    'paredes',
    'Paredes y pintura',
  );
  static const _techo = InspectionChecklistItem('techo', 'Techo y cielo falso');
  static const _ventanas = InspectionChecklistItem(
    'ventanas',
    'Ventanas, vidrios y persianas',
  );
  static const _electrico = InspectionChecklistItem(
    'electrico',
    'Interruptores, tomas y lámparas',
  );
  static const _desague = InspectionChecklistItem(
    'desague',
    'Rejilla y desagües',
  );

  static const _base = [
    _puerta,
    _pisos,
    _paredes,
    _techo,
    _ventanas,
    _electrico,
  ];

  static const Map<String, List<InspectionChecklistItem>> _byArea = {
    'general': [
      InspectionChecklistItem(
        'puerta_principal',
        'Puerta principal, cerradura y marco',
      ),
      InspectionChecklistItem('citofono', 'Citófono o timbre'),
    ],
    'sala': [
      ..._base,
      InspectionChecklistItem(
        'muebles_fijos',
        'Muebles fijos (centro de TV, repisas, panel)',
      ),
    ],
    'cocina': [
      ..._base,
      InspectionChecklistItem('meson', 'Mesón y cubierta'),
      InspectionChecklistItem(
        'muebles_cocina',
        'Muebles superiores e inferiores',
      ),
      InspectionChecklistItem('estufa', 'Estufa, horno y campana'),
      InspectionChecklistItem('lavaplatos', 'Lavaplatos y grifería'),
    ],
    'bano': [
      _puerta,
      _pisos,
      _paredes,
      _techo,
      _electrico,
      InspectionChecklistItem('sanitario', 'Sanitario'),
      InspectionChecklistItem('lavamanos', 'Lavamanos y mueble'),
      InspectionChecklistItem('ducha', 'Ducha, cabina y división'),
      InspectionChecklistItem('griferia', 'Grifería'),
      InspectionChecklistItem(
        'accesorios',
        'Accesorios (espejo, toalleros, jaboneras, porta papel)',
      ),
      _desague,
    ],
    'habitacion': [
      ..._base,
      InspectionChecklistItem('closet', 'Closet y vestier'),
    ],
    'estudio': _base,
    'lavadero': [
      _puerta,
      _pisos,
      _paredes,
      _electrico,
      InspectionChecklistItem('lavadero', 'Lavadero y tendedero'),
      InspectionChecklistItem('inst_lavadora', 'Instalación de lavadora'),
      InspectionChecklistItem('calentador', 'Calentador'),
      InspectionChecklistItem('breakers', 'Caja de breakers'),
    ],
    'balcon': [
      _puerta,
      _pisos,
      _paredes,
      _electrico,
      InspectionChecklistItem('baranda', 'Pasamanos y vidrieras'),
      _desague,
    ],
    'util': [_puerta, _pisos, _electrico],
    'parqueadero': [
      InspectionChecklistItem('puerta', 'Puerta o cerramiento'),
      _pisos,
      _electrico,
    ],
  };

  /// Elementos de una sección del tipo [areaType]. Vacío si el tipo no está
  /// en el catálogo.
  static List<InspectionChecklistItem> itemsFor(String areaType) =>
      _byArea[areaType] ?? const [];

  /// Nombre en pantalla de [itemSlug] dentro de una sección [areaType]. El
  /// slug si no está en el catálogo.
  static String itemName(String areaType, String itemSlug) {
    for (final item in itemsFor(areaType)) {
      if (item.slug == itemSlug) return item.name;
    }
    return itemSlug;
  }

  /// Tomas guiadas de una sección. `general` no tiene; `util` y
  /// `parqueadero` solo la de la puerta.
  static List<InspectionShotSlot> shotSlotsFor(String areaType) =>
      switch (areaType) {
        'general' => const [],
        'util' || 'parqueadero' => const [InspectionShotSlot.panoDoor],
        _ => InspectionShotSlot.values,
      };
}

/// Límites de la API de sincronización (`docs/inspections/api_sincronizacion.md`).
/// La app los respeta para que el envío no responda 422.
class InspectionLimits {
  InspectionLimits._();

  static const int maxAreasPerReport = 50;

  /// Nota mínima de un elemento en Regular o Malo, sin espacios a los lados.
  static const int minDefectNoteLength = 5;

  /// Llaves, controles y tarjetas: de 0 a 99.
  static const int maxAccessCount = 99;

  /// Lectura de un contador: 0 o más, hasta 9 dígitos enteros y 3 decimales.
  static const int maxReadingIntegerDigits = 9;
  static const int maxReadingDecimals = 3;

  static const int propertyLabelMax = 300;
  static const int unitLabelMax = 100;
  static const int contractNumberMax = 50;
  static const int generalNotesMax = 4000;
  static const int accessNotesMax = 2000;
  static const int areaNameMax = 100;
  static const int areaNotesMax = 2000;
  static const int itemNotesMax = 2000;
  static const int captionMax = 1000;
  static const int meterNumberMax = 50;

  /// Lectura válida para la API.
  static bool isValidReading(double value) {
    if (value.isNaN || value.isInfinite || value < 0) return false;
    if (value >= 1e9) return false;
    final scaled = value * 1000;
    return (scaled - scaled.roundToDouble()).abs() < 1e-6;
  }
}
