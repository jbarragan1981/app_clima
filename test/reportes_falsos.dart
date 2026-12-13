import 'package:app_clima/models/reporte.dart';
import 'package:app_clima/services/reportes_service.dart';

/// Guarda los reportes en memoria para probar las pantallas.
/// Con [falla] en verdadero simula un error al guardar.
class ReportesFalsos implements ReportesService {
  ReportesFalsos({this.falla = false});

  final bool falla;
  final List<Reporte> guardados = [];

  @override
  Future<void> guardar(Reporte reporte) async {
    if (falla) throw Exception('No se pudo guardar');
    guardados.add(reporte);
  }

  @override
  Future<List<Reporte>> listar() async => guardados.reversed.toList();

  @override
  Future<void> cerrar() async {}
}
