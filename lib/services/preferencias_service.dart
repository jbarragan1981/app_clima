import 'package:shared_preferences/shared_preferences.dart';

/// Recuerda en el dispositivo la ubicación elegida por el usuario.
class PreferenciasService {
  // Recibo el almacenamiento desde fuera para que las pruebas usen uno falso.
  PreferenciasService({SharedPreferencesAsync? almacenamiento})
    : _almacenamientoRecibido = almacenamiento;

  static const _claveUbicacion = 'ubicacion';

  final SharedPreferencesAsync? _almacenamientoRecibido;
  late final SharedPreferencesAsync _almacenamiento =
      _almacenamientoRecibido ?? SharedPreferencesAsync();

  /// Devuelve la latitud y la longitud guardadas, o null si no hay ninguna.
  Future<(double, double)?> leerUbicacion() async {
    try {
      final valores = await _almacenamiento.getStringList(_claveUbicacion);
      if (valores == null) return null;
      return (double.parse(valores[0]), double.parse(valores[1]));
    } catch (_) {
      // Si no se puede leer, la app sigue con la ciudad por defecto.
      return null;
    }
  }

  /// Guarda la ubicación; con `null` la borra.
  Future<void> guardarUbicacion((double, double)? coordenadas) async {
    try {
      if (coordenadas == null) {
        await _almacenamiento.remove(_claveUbicacion);
      } else {
        await _almacenamiento.setStringList(_claveUbicacion, [
          '${coordenadas.$1}',
          '${coordenadas.$2}',
        ]);
      }
    } catch (_) {
      // No poder guardar no debe impedir ver el clima.
    }
  }
}
