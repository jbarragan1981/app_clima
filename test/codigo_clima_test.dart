import 'package:app_clima/utils/codigo_clima.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('textoClima', () {
    test('describe cada grupo de códigos WMO', () {
      expect(textoClima(0), 'Despejado');
      expect(textoClima(2), 'Parcialmente nublado');
      expect(textoClima(3), 'Nublado');
      expect(textoClima(45), 'Niebla');
      expect(textoClima(53), 'Llovizna');
      expect(textoClima(63), 'Lluvia');
      expect(textoClima(81), 'Chubascos');
      expect(textoClima(95), 'Tormenta');
    });

    test('los extremos de un grupo dan el mismo texto', () {
      expect(textoClima(1), 'Parcialmente nublado');
      expect(textoClima(48), 'Niebla');
      expect(textoClima(57), 'Llovizna');
      expect(textoClima(67), 'Lluvia');
      expect(textoClima(82), 'Chubascos');
      expect(textoClima(99), 'Tormenta');
    });

    test('un código desconocido da Desconocido', () {
      expect(textoClima(4), 'Desconocido');
      expect(textoClima(100), 'Desconocido');
      expect(textoClima(-1), 'Desconocido');
    });
  });

  group('iconoClima', () {
    test('devuelve el ícono de cada grupo de códigos', () {
      expect(iconoClima(0), Icons.wb_sunny);
      expect(iconoClima(2), Icons.wb_cloudy);
      expect(iconoClima(3), Icons.cloud);
      expect(iconoClima(45), Icons.foggy);
      expect(iconoClima(53), Icons.grain);
      expect(iconoClima(63), Icons.water_drop);
      expect(iconoClima(81), Icons.umbrella);
      expect(iconoClima(95), Icons.thunderstorm);
    });

    test('un código desconocido da el ícono de ayuda', () {
      expect(iconoClima(4), Icons.help_outline);
      expect(iconoClima(100), Icons.help_outline);
    });
  });
}
