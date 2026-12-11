import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/clima.dart';

/// Consulta la API gratuita Open-Meteo para el clima de Guayaquil.
class ClimaService {
  static const String _host = 'api.open-meteo.com';
  static const String _ruta = '/v1/forecast';

  // Parámetros de la consulta para Guayaquil.
  static const Map<String, String> _parametros = {
    'latitude': '-2.19',
    'longitude': '-79.89',
    'current': 'temperature_2m,precipitation,weather_code',
    'daily':
        'weather_code,precipitation_probability_max,temperature_2m_max,temperature_2m_min',
    'timezone': 'America/Guayaquil',
    'forecast_days': '7',
  };

  /// Devuelve el clima actual y el resumen de hoy.
  /// Lanza una [Exception] si no hay internet o el código HTTP no es 200.
  Future<Clima> obtenerClima() async {
    final uri = Uri.https(_host, _ruta, _parametros);
    final respuesta = await http.get(uri);

    if (respuesta.statusCode != 200) {
      throw Exception('Error al consultar el clima (${respuesta.statusCode})');
    }

    final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
    return Clima.fromJson(json);
  }
}
