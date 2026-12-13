import 'package:app_clima/screens/pantalla_clima.dart';
import 'package:app_clima/services/clima_service.dart';
import 'package:app_clima/services/preferencias_service.dart';
import 'package:app_clima/services/ubicacion_service.dart';
import 'package:app_clima/widgets/tarjeta_clima_actual.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'datos_prueba.dart';
import 'geolocator_falso.dart';
import 'preferencias_falsas.dart';

/// Abre la pantalla con un clima y un GPS falsos.
/// En [peticiones] se guardan las consultas hechas a la API.
/// Cuando [sinConexion] devuelve true, la consulta falla.
Future<void> _abrirPantalla(
  WidgetTester tester,
  GeolocatorFalso geolocator, {
  List<http.Request>? peticiones,
  PreferenciasFalsas? preferencias,
  bool Function()? sinConexion,
}) async {
  final cliente = MockClient((peticion) async {
    peticiones?.add(peticion);
    if (sinConexion?.call() ?? false) {
      throw http.ClientException('Sin conexión');
    }
    return http.Response(jsonEjemplo, 200);
  });

  await tester.pumpWidget(
    MaterialApp(
      home: PantallaClima(
        servicio: ClimaService(cliente: cliente),
        ubicacionService: UbicacionService(geolocator: geolocator),
        preferenciasService: PreferenciasService(
          almacenamiento: preferencias ?? PreferenciasFalsas(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('El botón muestra mi ubicación y permite volver a Guayaquil', (
    tester,
  ) async {
    final peticiones = <http.Request>[];
    await _abrirPantalla(tester, GeolocatorFalso(), peticiones: peticiones);

    await tester.tap(find.text('Mi ubicación'));
    await tester.pumpAndSettle();

    expect(find.text('Clima en mi ubicación'), findsOneWidget);
    expect(find.textContaining('-0.18, -78.47'), findsOneWidget);
    expect(peticiones.last.url.queryParameters['latitude'], '-0.18');

    await tester.tap(find.text('Guayaquil'));
    await tester.pumpAndSettle();

    expect(find.text('Clima Guayaquil'), findsOneWidget);
    expect(peticiones.last.url.queryParameters['latitude'], '-2.19');
  });

  testWidgets('Si se niega el permiso avisa y sigue en Guayaquil', (
    tester,
  ) async {
    await _abrirPantalla(
      tester,
      GeolocatorFalso(
        permiso: LocationPermission.denied,
        permisoAlPedir: LocationPermission.denied,
      ),
    );

    await tester.tap(find.text('Mi ubicación'));
    await tester.pumpAndSettle();

    expect(
      find.text('No diste permiso para usar tu ubicación.'),
      findsOneWidget,
    );
    expect(find.text('Clima Guayaquil'), findsOneWidget);
    expect(find.text('Abrir ajustes'), findsNothing);
  });

  testWidgets('Con el GPS apagado ofrece abrir los ajustes', (tester) async {
    final geolocator = GeolocatorFalso(gpsEncendido: false);
    await _abrirPantalla(tester, geolocator);

    await tester.tap(find.text('Mi ubicación'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir ajustes'));

    expect(geolocator.vecesAjustesUbicacion, 1);
  });

  testWidgets('Al volver a abrir la app recuerda mi ubicación', (tester) async {
    final preferencias = PreferenciasFalsas();
    await _abrirPantalla(tester, GeolocatorFalso(), preferencias: preferencias);
    await tester.tap(find.text('Mi ubicación'));
    await tester.pumpAndSettle();

    // Se quita la pantalla para simular que la app se cerró.
    await tester.pumpWidget(const SizedBox());
    final peticiones = <http.Request>[];
    await _abrirPantalla(
      tester,
      GeolocatorFalso(),
      preferencias: preferencias,
      peticiones: peticiones,
    );

    expect(find.text('Clima en mi ubicación'), findsOneWidget);
    expect(peticiones.single.url.queryParameters['latitude'], '-0.18');
  });

  testWidgets('Al volver a Guayaquil olvida mi ubicación', (tester) async {
    final preferencias = PreferenciasFalsas();
    await _abrirPantalla(tester, GeolocatorFalso(), preferencias: preferencias);

    await tester.tap(find.text('Mi ubicación'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guayaquil'));
    await tester.pumpAndSettle();

    expect(preferencias.datos, isEmpty);
  });

  testWidgets('Sin conexión no muestra el clima del lugar anterior', (
    tester,
  ) async {
    var sinConexion = false;
    await _abrirPantalla(
      tester,
      GeolocatorFalso(),
      sinConexion: () => sinConexion,
    );

    sinConexion = true;
    await tester.tap(find.text('Mi ubicación'));
    await tester.pumpAndSettle();

    expect(find.text('Clima en mi ubicación'), findsOneWidget);
    expect(find.byType(TarjetaClimaActual), findsNothing);
    expect(find.textContaining('No se pudo obtener el clima'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
