class Clima {
  final double temperatura;
  final double precipitacion;
  final int codigoClima;
  final int probabilidadLluvia;
  final double maxima;
  final double minima;

  Clima({
    required this.temperatura,
    required this.precipitacion,
    required this.codigoClima,
    required this.probabilidadLluvia,
    required this.maxima,
    required this.minima,
  });

  factory Clima.fromJson(Map<String, dynamic> json) {
    final actual = json['current'];
    final diario = json['daily'];
    return Clima(
      temperatura: (actual['temperature_2m'] as num).toDouble(),
      precipitacion: (actual['precipitation'] as num).toDouble(),
      codigoClima: actual['weather_code'] as int,
      // Open-Meteo a veces manda null en la probabilidad; lo tomo como 0.
      probabilidadLluvia:
          (diario['precipitation_probability_max'][0] as num?)?.toInt() ?? 0,
      maxima: (diario['temperature_2m_max'][0] as num).toDouble(),
      minima: (diario['temperature_2m_min'][0] as num).toDouble(),
    );
  }
}