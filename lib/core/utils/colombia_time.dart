/// Fechas en hora Colombia (UTC−5, sin horario de verano).
///
/// El backend decide "hoy" con la hora de Colombia (`?today=true`, la regla de
/// check-in del mismo día). Usar la zona del teléfono fallaría si el asesor lo
/// tiene en otra zona, así que se calcula desde UTC con el desfase fijo.
library;

const Duration _colombiaOffset = Duration(hours: -5);

/// Hora de pared en Colombia para el instante [instant] (por defecto, ahora).
///
/// El resultado es un `DateTime` UTC cuyos campos (año, día, hora…) son los
/// de Colombia: sirve para comparar fechas y formatear, no como instante.
DateTime colombiaWallTime([DateTime? instant]) =>
    (instant ?? DateTime.now()).toUtc().add(_colombiaOffset);

/// Fecha de hoy (sin hora) en Colombia.
DateTime colombiaToday([DateTime? now]) => dateOnly(colombiaWallTime(now));

/// Quita la hora: deja año, mes y día en UTC para comparar fechas.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Lunes de la semana (ISO) de [date].
DateTime mondayOf(DateTime date) =>
    dateOnly(date).subtract(Duration(days: date.weekday - DateTime.monday));
