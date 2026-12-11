/// Un día del pronóstico semanal.
class PronosticoDia {
  final DateTime fecha;
  final int codigoClima;
  final int probabilidadLluvia;
  final double maxima;
  final double minima;

  PronosticoDia({
    required this.fecha,
    required this.codigoClima,
    required this.probabilidadLluvia,
    required this.maxima,
    required this.minima,
  });

  /// Arma la lista de días a partir del bloque `daily` de Open-Meteo,
  /// tomando cada posición de sus listas.
  static List<PronosticoDia> listaDesdeJson(Map<String, dynamic> json) {
    final diario = json['daily'];
    final fechas = diario['time'] as List;

    return List.generate(fechas.length, (i) {
      return PronosticoDia(
        fecha: DateTime.parse(fechas[i] as String),
        codigoClima: diario['weather_code'][i] as int,
        probabilidadLluvia:
            (diario['precipitation_probability_max'][i] as num?)?.toInt() ?? 0,
        maxima: (diario['temperature_2m_max'][i] as num).toDouble(),
        minima: (diario['temperature_2m_min'][i] as num).toDouble(),
      );
    });
  }
}
