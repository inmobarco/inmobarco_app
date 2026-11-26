/// Rutas de prospección del asesor (`GET /scheduling/routes`).
///
/// El backend agrupa día → rutas → conjuntos y ya entrega todo ordenado
/// (`day_of_week`, `priority`, `visit_order`), así que aquí solo se mapea:
/// nada se reordena para no perder el criterio del servidor.
///
/// La app no crea, edita ni borra rutas (eso vive en el panel de staff). Lo
/// único que escribe es el check-in de cada conjunto (`POST
/// /scheduling/check-ins`), que llega de vuelta en `check_in_id`/`visited_at`.
library;

import '../../core/utils/colombia_time.dart';

/// Un conjunto residencial dentro de una ruta.
class RouteComplex {
  const RouteComplex({
    this.complexId,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.visitOrder,
    this.checkInId,
    this.visitedAt,
  });

  final int? complexId;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;

  /// Posición dentro de la ruta. El backend permite null (`NULLS LAST`).
  final int? visitOrder;

  /// Id del check-in de esta semana, o null si aún no se ha visitado.
  final int? checkInId;

  /// Momento del check-in, en UTC. Null si aún no se ha visitado.
  final DateTime? visitedAt;

  /// Con check-in hecho ya no se puede volver a marcar ni editar.
  bool get isVisited => checkInId != null || visitedAt != null;

  factory RouteComplex.fromJson(Map<String, dynamic> json) => RouteComplex(
    complexId: _asInt(json['complex_id']),
    name: json['name']?.toString() ?? '',
    address: _asText(json['address']),
    latitude: _asDouble(json['latitude']),
    longitude: _asDouble(json['longitude']),
    visitOrder: _asInt(json['visit_order']),
    checkInId: _asInt(json['check_in_id']),
    visitedAt: _asUtc(json['visited_at']),
  );
}

/// Una ruta asignada al asesor para un día concreto.
class AdvisorRoute {
  const AdvisorRoute({
    this.assignmentId,
    this.routeId,
    required this.name,
    this.notes,
    this.priority,
    required this.complexes,
  });

  /// Id de la asignación (asesor + ruta + día). Es la clave con la que el
  /// backend agrupa: una misma ruta puede estar asignada varios días.
  final int? assignmentId;
  final int? routeId;
  final String name;
  final String? notes;
  final int? priority;
  final List<RouteComplex> complexes;

  factory AdvisorRoute.fromJson(Map<String, dynamic> json) => AdvisorRoute(
    assignmentId: _asInt(json['assignment_id']),
    routeId: _asInt(json['route_id']),
    name: json['route_name']?.toString() ?? 'Ruta sin nombre',
    notes: _asText(json['notes']),
    priority: _asInt(json['priority']),
    complexes: _asMapList(
      json['complexes'],
    ).map(RouteComplex.fromJson).toList(),
  );
}

/// Las rutas del asesor para un día de la semana (ISODOW: 1 = lunes).
class AdvisorRouteDay {
  const AdvisorRouteDay({
    required this.dayOfWeek,
    this.date,
    required this.routes,
  });

  final int dayOfWeek;

  /// Fecha que corresponde a este día en la semana en curso (solo fecha,
  /// UTC). Las respuestas cacheadas antes de que el backend la enviara no la
  /// traen.
  final DateTime? date;
  final List<AdvisorRoute> routes;

  factory AdvisorRouteDay.fromJson(Map<String, dynamic> json) =>
      AdvisorRouteDay(
        dayOfWeek: _asInt(json['day_of_week']) ?? 0,
        date: _asDate(json['date']),
        routes: _asMapList(json['routes']).map(AdvisorRoute.fromJson).toList(),
      );

  /// Parsea la respuesta completa del endpoint.
  static List<AdvisorRouteDay> listFromJson(List<dynamic> data) => data
      .whereType<Map>()
      .map((e) => AdvisorRouteDay.fromJson(Map<String, dynamic>.from(e)))
      .toList();

  /// Indica si la respuesta cruda [data] es de la semana de [today].
  ///
  /// El estado de visita es semanal: un rutero cacheado de la semana pasada
  /// trae check-ins que ya no cuentan. Sin ningún `date` (caché anterior a
  /// los check-ins) no se puede saber, así que se trata como vencido.
  static bool isFromWeekOf(List<dynamic> data, DateTime today) {
    final monday = mondayOf(today);
    for (final day in listFromJson(data)) {
      final date = day.date;
      if (date != null && mondayOf(date) == monday) return true;
    }
    return false;
  }

  /// Copia de [data] con todos los conjuntos sin visitar: lo que se muestra
  /// de un rutero de otra semana mientras llega el de la semana en curso.
  static List<Map<String, dynamic>> clearVisits(List<dynamic> data) =>
      _mapComplexes(data, (_, _, complex) {
        complex['check_in_id'] = null;
        complex['visited_at'] = null;
      });

  /// Copia de [data] con el conjunto [complexId] de la asignación
  /// [assignmentId] marcado como visitado.
  ///
  /// Así el check-in recién hecho queda en el caché y se ve sin red, sin
  /// esperar a que el rutero se vuelva a descargar.
  static List<Map<String, dynamic>> markVisited(
    List<dynamic> data, {
    required int assignmentId,
    required int complexId,
    required DateTime visitedAt,
    int? checkInId,
  }) => _mapComplexes(data, (_, route, complex) {
    if (_asInt(route['assignment_id']) != assignmentId ||
        _asInt(complex['complex_id']) != complexId) {
      return;
    }
    complex['check_in_id'] = checkInId ?? complex['check_in_id'];
    complex['visited_at'] = visitedAt.toUtc().toIso8601String();
  });

  /// Copia profunda de [data] aplicando [edit] a cada conjunto.
  static List<Map<String, dynamic>> _mapComplexes(
    List<dynamic> data,
    void Function(
      Map<String, dynamic> day,
      Map<String, dynamic> route,
      Map<String, dynamic> complex,
    )
    edit,
  ) {
    return data.whereType<Map>().map((rawDay) {
      final day = Map<String, dynamic>.from(rawDay);
      day['routes'] = _asMapList(day['routes']).map((route) {
        route['complexes'] = _asMapList(route['complexes']).map((complex) {
          edit(day, route, complex);
          return complex;
        }).toList();
        return route;
      }).toList();
      return day;
    }).toList();
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

/// `numeric` de Postgres puede llegar como número o como string.
double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

/// `visited_at` llega en UTC (ISO 8601 con desfase).
DateTime? _asUtc(dynamic value) {
  final text = _asText(value);
  return text == null ? null : DateTime.tryParse(text)?.toUtc();
}

/// `date` llega como `YYYY-MM-DD`.
DateTime? _asDate(dynamic value) {
  final text = _asText(value);
  if (text == null) return null;
  final parsed = DateTime.tryParse(text);
  return parsed == null ? null : dateOnly(parsed);
}

String? _asText(dynamic value) {
  final text = value?.toString().trim();
  return (text == null || text.isEmpty) ? null : text;
}

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}
