import 'package:app_clima/models/clima.dart';
import 'package:app_clima/models/pronostico_dia.dart';
import 'package:flutter_test/flutter_test.dart';

import 'datos_prueba.dart';

void main() {
  group('Clima.fromJson', () {
    test('lee los valores actuales y los del primer día', () {
      final clima = Clima.fromJson(mapaEjemplo());

      expect(clima.temperatura, 28.5);
      expect(clima.precipitacion, 0.2);
      expect(clima.codigoClima, 3);
      expect(clima.probabilidadLluvia, 40);
      expect(clima.maxima, 31.2);
      expect(clima.minima, 23.4);
    });

    test('deja la probabilidad de lluvia en 0 si la API manda null', () {
      final clima = Clima.fromJson(mapaConProbabilidadNula());

      expect(clima.probabilidadLluvia, 0);
      // Lo demás no se ve afectado.
      expect(clima.maxima, 31.2);
      expect(clima.minima, 23.4);
    });
  });

  group('PronosticoDia.listaDesdeJson', () {
    test('devuelve 7 días', () {
      final dias = PronosticoDia.listaDesdeJson(mapaEjemplo());

      expect(dias, hasLength(7));
    });

    test('lee la fecha de cada día', () {
      final dias = PronosticoDia.listaDesdeJson(mapaEjemplo());

      expect(dias.first.fecha, DateTime(2026, 12, 12));
      expect(dias[3].fecha, DateTime(2026, 12, 15));
      expect(dias.last.fecha, DateTime(2026, 12, 18));
    });

    test('toma los valores de la posición que corresponde a cada día', () {
      final dias = PronosticoDia.listaDesdeJson(mapaEjemplo());

      final primero = dias.first;
      expect(primero.codigoClima, 3);
      expect(primero.probabilidadLluvia, 40);
      expect(primero.maxima, 31.2);
      expect(primero.minima, 23.4);

      final cuarto = dias[3];
      expect(cuarto.codigoClima, 2);
      expect(cuarto.probabilidadLluvia, 10);
      expect(cuarto.maxima, 32.1);
      expect(cuarto.minima, 23.9);

      final ultimo = dias.last;
      expect(ultimo.codigoClima, 45);
      expect(ultimo.probabilidadLluvia, 25);
      expect(ultimo.maxima, 31.7);
      expect(ultimo.minima, 23.6);
    });

    test('deja la probabilidad en 0 solo en el día con null', () {
      final dias = PronosticoDia.listaDesdeJson(mapaConProbabilidadNula());

      expect(dias, hasLength(7));
      expect(dias.first.probabilidadLluvia, 0);
      expect(dias[1].probabilidadLluvia, 55);
    });
  });
}
