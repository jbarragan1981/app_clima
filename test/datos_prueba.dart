import 'dart:convert';

/// Respuesta de ejemplo de Open-Meteo para Guayaquil, con 7 días.
/// Es la misma forma que devuelve la API con los parámetros de ClimaService.
const String jsonEjemplo = '''
{
  "latitude": -2.1875,
  "longitude": -79.875,
  "timezone": "America/Guayaquil",
  "current": {
    "time": "2026-12-12T10:00",
    "interval": 900,
    "temperature_2m": 28.5,
    "precipitation": 0.2,
    "weather_code": 3
  },
  "daily": {
    "time": [
      "2026-12-12",
      "2026-12-13",
      "2026-12-14",
      "2026-12-15",
      "2026-12-16",
      "2026-12-17",
      "2026-12-18"
    ],
    "weather_code": [3, 80, 61, 2, 63, 95, 45],
    "precipitation_probability_max": [40, 55, 70, 10, 65, 80, 25],
    "temperature_2m_max": [31.2, 30.4, 29.8, 32.1, 30.0, 28.9, 31.7],
    "temperature_2m_min": [23.4, 23.1, 22.8, 23.9, 23.0, 22.5, 23.6]
  }
}
''';

/// El JSON de ejemplo ya decodificado, tal como lo reciben los modelos.
Map<String, dynamic> mapaEjemplo() {
  return jsonDecode(jsonEjemplo) as Map<String, dynamic>;
}

/// Copia del JSON de ejemplo con la probabilidad de lluvia del primer día
/// en `null`, como a veces lo manda Open-Meteo.
Map<String, dynamic> mapaConProbabilidadNula() {
  final mapa = mapaEjemplo();
  final diario = mapa['daily'] as Map<String, dynamic>;
  final probabilidades = diario['precipitation_probability_max'] as List;
  probabilidades[0] = null;
  return mapa;
}
