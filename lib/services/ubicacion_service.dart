import 'package:geolocator/geolocator.dart';

/// Razones por las que no se puede obtener la ubicación.
enum MotivoUbicacion { gpsApagado, denegado, denegadoSiempre, sinSenal }

/// Error al obtener la ubicación, con un mensaje para mostrar en pantalla.
class UbicacionException implements Exception {
  final MotivoUbicacion motivo;

  const UbicacionException(this.motivo);

  String get mensaje => switch (motivo) {
    MotivoUbicacion.gpsApagado => 'Activa la ubicación del dispositivo.',
    MotivoUbicacion.denegado => 'No diste permiso para usar tu ubicación.',
    MotivoUbicacion.denegadoSiempre =>
      'El permiso de ubicación está bloqueado. Actívalo en los ajustes.',
    MotivoUbicacion.sinSenal =>
      'No se pudo obtener tu ubicación. Inténtalo de nuevo.',
  };

  /// Indica si el usuario tiene que cambiar algo en los ajustes del teléfono.
  bool get seResuelveEnAjustes =>
      motivo == MotivoUbicacion.gpsApagado ||
      motivo == MotivoUbicacion.denegadoSiempre;
}

/// Pide el permiso de ubicación y devuelve la posición del dispositivo.
class UbicacionService {
  // Recibo el plugin desde fuera para que las pruebas usen uno falso y no
  // dependan del GPS.
  UbicacionService({GeolocatorPlatform? geolocator})
    : _geolocator = geolocator ?? GeolocatorPlatform.instance;

  final GeolocatorPlatform _geolocator;

  /// Devuelve la latitud y la longitud actuales.
  /// Lanza una [UbicacionException] si no se pueden obtener.
  Future<(double, double)> obtenerUbicacion() async {
    if (!await _geolocator.isLocationServiceEnabled()) {
      throw const UbicacionException(MotivoUbicacion.gpsApagado);
    }

    var permiso = await _geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await _geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied) {
      throw const UbicacionException(MotivoUbicacion.denegado);
    }
    if (permiso == LocationPermission.deniedForever) {
      throw const UbicacionException(MotivoUbicacion.denegadoSiempre);
    }

    try {
      final posicion = await _geolocator.getCurrentPosition(
        // En Android usa el localizador del sistema, que no pide activar la
        // "precisión de la ubicación" de Google.
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.low,
          forceLocationManager: true,
          timeLimit: const Duration(seconds: 10),
        ),
      );
      return (posicion.latitude, posicion.longitude);
    } on LocationServiceDisabledException {
      throw const UbicacionException(MotivoUbicacion.gpsApagado);
    } catch (_) {
      // Con ubicación aproximada Android puede tardar en dar una posición
      // nueva; si pasan los 10 segundos uso la última que conozca.
      final anterior = await _ultimaPosicion();
      if (anterior == null) {
        throw const UbicacionException(MotivoUbicacion.sinSenal);
      }
      return (anterior.latitude, anterior.longitude);
    }
  }

  /// Última posición guardada por el sistema, o null si no hay ninguna.
  Future<Position?> _ultimaPosicion() async {
    try {
      return await _geolocator.getLastKnownPosition(forceLocationManager: true);
    } catch (_) {
      // En la web esta consulta no está disponible.
      return null;
    }
  }

  /// Abre los ajustes donde se corrige el problema indicado.
  Future<void> abrirAjustes(MotivoUbicacion motivo) async {
    if (motivo == MotivoUbicacion.gpsApagado) {
      await _geolocator.openLocationSettings();
    } else {
      await _geolocator.openAppSettings();
    }
  }
}
