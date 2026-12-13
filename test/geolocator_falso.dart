import 'package:geolocator/geolocator.dart';

/// Geolocator de mentira: responde lo que cada prueba necesita.
class GeolocatorFalso extends GeolocatorPlatform {
  GeolocatorFalso({
    this.gpsEncendido = true,
    this.permiso = LocationPermission.whileInUse,
    this.permisoAlPedir = LocationPermission.whileInUse,
    this.errorAlLeer,
    this.hayUltimaPosicion = false,
  });

  final bool gpsEncendido;

  /// Permiso que ya tiene la app.
  final LocationPermission permiso;

  /// Permiso que queda después de pedirlo.
  final LocationPermission permisoAlPedir;

  /// Si no es null, se lanza al leer la posición.
  final Object? errorAlLeer;

  /// Indica si el sistema tiene guardada una posición anterior.
  final bool hayUltimaPosicion;

  int vecesPedido = 0;
  int vecesAjustesApp = 0;
  int vecesAjustesUbicacion = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => gpsEncendido;

  @override
  Future<LocationPermission> checkPermission() async => permiso;

  @override
  Future<LocationPermission> requestPermission() async {
    vecesPedido++;
    return permisoAlPedir;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    if (errorAlLeer != null) throw errorAlLeer!;
    return _posicion(-0.18, -78.47);
  }

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => hayUltimaPosicion ? _posicion(-2.9, -79.0) : null;

  Position _posicion(double latitud, double longitud) {
    return Position(
      latitude: latitud,
      longitude: longitud,
      timestamp: DateTime(2026, 12, 12),
      accuracy: 100,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  @override
  Future<bool> openAppSettings() async {
    vecesAjustesApp++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    vecesAjustesUbicacion++;
    return true;
  }
}
