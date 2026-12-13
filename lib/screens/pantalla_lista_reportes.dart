import 'package:material_ui/material_ui.dart';

import '../models/reporte.dart';
import '../services/reportes_service.dart';

/// Muestra los reportes guardados en el dispositivo.
class PantallaListaReportes extends StatefulWidget {
  final ReportesService servicio;

  const PantallaListaReportes({super.key, required this.servicio});

  @override
  State<PantallaListaReportes> createState() => _PantallaListaReportesState();
}

class _PantallaListaReportesState extends State<PantallaListaReportes> {
  late final Future<List<Reporte>> _reportes = widget.servicio.listar();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes guardados')),
      body: FutureBuilder<List<Reporte>>(
        future: _reportes,
        builder: (context, respuesta) {
          if (respuesta.hasError) {
            return const Center(
              child: Text('No se pudieron leer los reportes.'),
            );
          }
          if (!respuesta.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reportes = respuesta.data!;
          if (reportes.isEmpty) {
            return const Center(
              child: Text('Todavía no hay reportes guardados.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reportes.length,
            itemBuilder: (context, posicion) =>
                _construirTarjeta(context, reportes[posicion]),
          );
        },
      ),
    );
  }

  Widget _construirTarjeta(BuildContext context, Reporte reporte) {
    final textos = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(reporte.tipo, style: textos.titleMedium),
            Text(_formatearFecha(reporte.fecha), style: textos.bodySmall),
            Text('Lugar: ${reporte.lugar}'),
            Text(reporte.descripcion),
            Text(
              'Reportado por ${reporte.nombre} · ${reporte.telefono}',
              style: textos.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// Devuelve la fecha en formato dd/mm/aaaa HH:mm.
  String _formatearFecha(DateTime fecha) {
    String dosCifras(int valor) => valor.toString().padLeft(2, '0');
    return '${dosCifras(fecha.day)}/${dosCifras(fecha.month)}/${fecha.year} '
        '${dosCifras(fecha.hour)}:${dosCifras(fecha.minute)}';
  }
}
