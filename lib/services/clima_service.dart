import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/clima.dart';
import '../models/pronostico_dia.dart';

/// Consulta la API gratuita Open-Meteo. Por defecto pide el clima de Guayaquil.
class ClimaService {
  static const String _host = 'api.open-meteo.com';
  static const String _ruta = '/v1/forecast';

  // Parámetros de la consulta para Guayaquil.
  static const Map<String, String> _parametros = {
    'latitude': '-2.19',
    'longitude': '-79.89',
    'current': 'temperature_2m,precipitation,weather_code',
    'daily': 'weather_code,precipitation_probability_max,temperature_2m_max,temperature_2m_min',
    'timezone': 'America/Guayaquil',
    'forecast_days': '7',
  };

  // Recibo el cliente desde fuera para que las pruebas usen uno falso y no
  // dependan de internet.
  ClimaService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  /// Hace la consulta y devuelve el JSON decodificado.
  /// Si llegan [latitud] y [longitud], consulta ese lugar en vez de Guayaquil.
  /// Lanza una [Exception] si no hay internet o el código HTTP no es 200.
  Future<Map<String, dynamic>> _consultar({
    double? latitud,
    double? longitud,
  }) async {
    final uri = Uri.https(_host, _ruta, {
      ..._parametros,
      if (latitud != null && longitud != null) ...{
        'latitude': '$latitud',
        'longitude': '$longitud',
        // La API deduce la zona horaria a partir de las coordenadas.
        'timezone': 'auto',
      },
    });
    final respuesta = await _cliente.get(uri);

    if (respuesta.statusCode != 200) {
      throw Exception('Error al consultar el clima (${respuesta.statusCode})');
    }

    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  /// Devuelve el clima actual y el resumen de hoy.
  Future<Clima> obtenerClima() async {
    return Clima.fromJson(await _consultar());
  }

  /// Devuelve el clima actual y el pronóstico con una sola consulta.
  /// Sin coordenadas devuelve los datos de Guayaquil.
  Future<(Clima, List<PronosticoDia>)> obtenerClimaYPronostico({
    double? latitud,
    double? longitud,
  }) async {
    final json = await _consultar(latitud: latitud, longitud: longitud);
    return (Clima.fromJson(json), PronosticoDia.listaDesdeJson(json));
  }

  /// Devuelve el pronóstico de los próximos 7 días.
  Future<List<PronosticoDia>> obtenerPronostico() async {
    return PronosticoDia.listaDesdeJson(await _consultar());
  }
}
