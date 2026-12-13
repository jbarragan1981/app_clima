import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Almacenamiento en memoria para no depender del dispositivo en las pruebas.
class PreferenciasFalsas extends Fake implements SharedPreferencesAsync {
  final Map<String, List<String>> datos = {};

  @override
  Future<List<String>?> getStringList(String key) async => datos[key];

  @override
  Future<void> setStringList(String key, List<String> value) async {
    datos[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    datos.remove(key);
  }
}
