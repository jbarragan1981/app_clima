import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/reporte.dart';

/// Guarda y lee los reportes en una base SQLite del dispositivo.
class ReportesService {
  // Recibo la fábrica y la ruta para que las pruebas usen SQLite en el equipo.
  ReportesService({DatabaseFactory? fabrica, String? ruta})
    : _fabricaRecibida = fabrica,
      _rutaRecibida = ruta;

  static const _archivo = 'reportes.db';
  static const _tabla = 'reportes';

  final DatabaseFactory? _fabricaRecibida;
  final String? _rutaRecibida;
  Database? _baseDatos;

  /// Abre la base la primera vez que se usa y crea la tabla si no existe.
  Future<Database> _abrir() async {
    if (_baseDatos != null) return _baseDatos!;

    final fabrica = _fabricaRecibida ?? databaseFactory;
    final ruta =
        _rutaRecibida ?? join(await fabrica.getDatabasesPath(), _archivo);

    return _baseDatos = await fabrica.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (baseDatos, version) => baseDatos.execute('''
          CREATE TABLE $_tabla (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tipo TEXT NOT NULL,
            lugar TEXT NOT NULL,
            descripcion TEXT NOT NULL,
            nombre TEXT NOT NULL,
            telefono TEXT NOT NULL,
            fecha TEXT NOT NULL
          )
        '''),
      ),
    );
  }

  /// Guarda un reporte nuevo.
  Future<void> guardar(Reporte reporte) async {
    final baseDatos = await _abrir();
    await baseDatos.insert(_tabla, reporte.toMap());
  }

  /// Devuelve los reportes, del más reciente al más antiguo.
  Future<List<Reporte>> listar() async {
    final baseDatos = await _abrir();
    final filas = await baseDatos.query(_tabla, orderBy: 'fecha DESC, id DESC');
    return filas.map(Reporte.fromMap).toList();
  }

  /// Cierra la base de datos.
  Future<void> cerrar() async {
    await _baseDatos?.close();
    _baseDatos = null;
  }
}
