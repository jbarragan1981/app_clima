import 'dart:async';

import 'package:app_clima/services/ubicacion_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import 'geolocator_falso.dart';

/// Comprueba que la operación falle por el [motivo] indicado.
Matcher _fallaPor(MotivoUbicacion motivo) => throwsA(
  isA<UbicacionException>().having((e) => e.motivo, 'motivo', motivo),
);

void main() {
  group('UbicacionService.obtenerUbicacion', () {
    test('con permiso devuelve las coordenadas sin volver a pedirlo', () async {
      final geolocator = GeolocatorFalso();
      final servicio = UbicacionService(geolocator: geolocator);

      expect(await servicio.obtenerUbicacion(), (-0.18, -78.47));
      expect(geolocator.vecesPedido, 0);
    });

    test('sin permiso lo pide y, si se acepta, devuelve la posición', () async {
      final geolocator = GeolocatorFalso(permiso: LocationPermission.denied);
      final servicio = UbicacionService(geolocator: geolocator);

      expect(await servicio.obtenerUbicacion(), (-0.18, -78.47));
      expect(geolocator.vecesPedido, 1);
    });

    test('falla si el usuario niega el permiso', () {
      final servicio = UbicacionService(
        geolocator: GeolocatorFalso(
          permiso: LocationPermission.denied,
          permisoAlPedir: LocationPermission.denied,
        ),
      );

      expect(servicio.obtenerUbicacion(), _fallaPor(MotivoUbicacion.denegado));
    });

    test('falla si el permiso está bloqueado', () {
      final servicio = UbicacionService(
        geolocator: GeolocatorFalso(
          permiso: LocationPermission.denied,
          permisoAlPedir: LocationPermission.deniedForever,
        ),
      );

      expect(
        servicio.obtenerUbicacion(),
        _fallaPor(MotivoUbicacion.denegadoSiempre),
      );
    });

    test('falla si el GPS está apagado, sin pedir permiso', () async {
      final geolocator = GeolocatorFalso(
        gpsEncendido: false,
        permiso: LocationPermission.denied,
      );
      final servicio = UbicacionService(geolocator: geolocator);

      await expectLater(
        servicio.obtenerUbicacion(),
        _fallaPor(MotivoUbicacion.gpsApagado),
      );
      expect(geolocator.vecesPedido, 0);
    });

    test('si se agota el tiempo usa la última posición conocida', () async {
      final servicio = UbicacionService(
        geolocator: GeolocatorFalso(
          errorAlLeer: TimeoutException('GPS'),
          hayUltimaPosicion: true,
        ),
      );

      expect(await servicio.obtenerUbicacion(), (-2.9, -79.0));
    });

    test('falla si se agota el tiempo y no hay posición anterior', () {
      final servicio = UbicacionService(
        geolocator: GeolocatorFalso(errorAlLeer: TimeoutException('GPS')),
      );

      expect(servicio.obtenerUbicacion(), _fallaPor(MotivoUbicacion.sinSenal));
    });
  });

  group('UbicacionService.abrirAjustes', () {
    test('con el GPS apagado abre los ajustes de ubicación', () async {
      final geolocator = GeolocatorFalso();
      final servicio = UbicacionService(geolocator: geolocator);

      await servicio.abrirAjustes(MotivoUbicacion.gpsApagado);

      expect(geolocator.vecesAjustesUbicacion, 1);
      expect(geolocator.vecesAjustesApp, 0);
    });

    test('con el permiso bloqueado abre los ajustes de la app', () async {
      final geolocator = GeolocatorFalso();
      final servicio = UbicacionService(geolocator: geolocator);

      await servicio.abrirAjustes(MotivoUbicacion.denegadoSiempre);

      expect(geolocator.vecesAjustesApp, 1);
      expect(geolocator.vecesAjustesUbicacion, 0);
    });
  });
}
