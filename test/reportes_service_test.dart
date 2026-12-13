import 'dart:io';

import 'package:app_clima/models/reporte.dart';
import 'package:app_clima/services/reportes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Reporte _reporte({String tipo = 'Inundación', required DateTime fecha}) {
  return Reporte(
    tipo: tipo,
    lugar: 'Av. 9 de Octubre',
    descripcion: 'La calle está anegada',
    nombre: 'Ana Pérez',
    telefono: '0991234567',
    fecha: fecha,
  );
}

void main() {
  late Directory carpeta;
  late ReportesService servicio;

  ReportesService crearServicio() => ReportesService(
    fabrica: databaseFactoryFfi,
    ruta: join(carpeta.path, 'reportes.db'),
  );

  setUpAll(sqfliteFfiInit);

  // Cada prueba usa una base nueva en una carpeta temporal.
  setUp(() async {
    carpeta = await Directory.systemTemp.createTemp('reportes');
    servicio = crearServicio();
  });

  tearDown(() async {
    await servicio.cerrar();
    await carpeta.delete(recursive: true);
  });

  test('Sin reportes devuelve una lista vacía', () async {
    expect(await servicio.listar(), isEmpty);
  });

  test('Guarda todos los campos de un reporte', () async {
    await servicio.guardar(_reporte(fecha: DateTime(2026, 12, 13, 8, 30)));

    final guardado = (await servicio.listar()).single;

    expect(guardado.id, isNotNull);
    expect(guardado.tipo, 'Inundación');
    expect(guardado.lugar, 'Av. 9 de Octubre');
    expect(guardado.descripcion, 'La calle está anegada');
    expect(guardado.nombre, 'Ana Pérez');
    expect(guardado.telefono, '0991234567');
    expect(guardado.fecha, DateTime(2026, 12, 13, 8, 30));
  });

  test('Lista primero el reporte más reciente', () async {
    await servicio.guardar(
      _reporte(tipo: 'Nuevo', fecha: DateTime(2026, 12, 13)),
    );
    await servicio.guardar(
      _reporte(tipo: 'Antiguo', fecha: DateTime(2026, 1, 5)),
    );

    final tipos = (await servicio.listar()).map((r) => r.tipo);

    expect(tipos, ['Nuevo', 'Antiguo']);
  });

  test('Los reportes siguen ahí al volver a abrir la base', () async {
    await servicio.guardar(_reporte(fecha: DateTime(2026, 12, 13)));
    await servicio.cerrar();

    servicio = crearServicio();

    expect(await servicio.listar(), hasLength(1));
  });
}
