import 'package:app_clima/services/clima_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'datos_prueba.dart';

/// Servicio cuyo cliente falso siempre responde con [codigo] y [cuerpo].
/// Si se pasa [peticiones], guarda ahí cada petición recibida.
ClimaService _servicioFalso(
  int codigo,
  String cuerpo, {
  List<http.Request>? peticiones,
}) {
  final cliente = MockClient((peticion) async {
    peticiones?.add(peticion);
    return http.Response(cuerpo, codigo);
  });
  return ClimaService(cliente: cliente);
}

void main() {
  group('ClimaService con respuesta 200', () {
    test('obtenerClimaYPronostico devuelve el clima y los 7 días', () async {
      final servicio = _servicioFalso(200, jsonEjemplo);

      final (clima, pronostico) = await servicio.obtenerClimaYPronostico();

      expect(clima.temperatura, 28.5);
      expect(clima.codigoClima, 3);
      expect(clima.probabilidadLluvia, 40);
      expect(pronostico, hasLength(7));
      expect(pronostico.first.fecha, DateTime(2026, 12, 12));
      expect(pronostico.last.maxima, 31.7);
    });

    test('obtenerClima devuelve el clima actual y el resumen de hoy', () async {
      final servicio = _servicioFalso(200, jsonEjemplo);

      final clima = await servicio.obtenerClima();

      expect(clima.temperatura, 28.5);
      expect(clima.precipitacion, 0.2);
      expect(clima.maxima, 31.2);
      expect(clima.minima, 23.4);
    });

    test('obtenerPronostico devuelve los 7 días con sus valores', () async {
      final servicio = _servicioFalso(200, jsonEjemplo);

      final pronostico = await servicio.obtenerPronostico();

      expect(pronostico, hasLength(7));
      expect(pronostico[1].codigoClima, 80);
      expect(pronostico[1].probabilidadLluvia, 55);
      expect(pronostico[1].minima, 23.1);
    });
  });

  group('ClimaService: la petición', () {
    test('va a Open-Meteo con las coordenadas y zona de Guayaquil', () async {
      final peticiones = <http.Request>[];
      final servicio = _servicioFalso(200, jsonEjemplo, peticiones: peticiones);

      await servicio.obtenerClima();

      expect(peticiones, hasLength(1));
      final uri = peticiones.single.url;
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.path, '/v1/forecast');
      expect(uri.queryParameters['latitude'], '-2.19');
      expect(uri.queryParameters['longitude'], '-79.89');
      expect(uri.queryParameters['timezone'], 'America/Guayaquil');
    });

    test('con coordenadas consulta ese lugar y su zona horaria', () async {
      final peticiones = <http.Request>[];
      final servicio = _servicioFalso(200, jsonEjemplo, peticiones: peticiones);

      await servicio.obtenerClimaYPronostico(latitud: -0.18, longitud: -78.47);

      final uri = peticiones.single.url;
      expect(uri.queryParameters['latitude'], '-0.18');
      expect(uri.queryParameters['longitude'], '-78.47');
      expect(uri.queryParameters['timezone'], 'auto');
      expect(uri.queryParameters['forecast_days'], '7');
    });

    test('obtenerClimaYPronostico hace una sola consulta', () async {
      final peticiones = <http.Request>[];
      final servicio = _servicioFalso(200, jsonEjemplo, peticiones: peticiones);

      await servicio.obtenerClimaYPronostico();

      expect(peticiones, hasLength(1));
    });
  });

  group('ClimaService con error HTTP', () {
    test('una respuesta 500 lanza una Exception que menciona el código', () {
      final servicio = _servicioFalso(500, 'Error interno');

      expect(
        servicio.obtenerClima(),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'texto',
            contains('500'),
          ),
        ),
      );
    });
  });
}
