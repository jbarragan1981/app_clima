import 'package:material_ui/material_ui.dart';

import '../models/pronostico_dia.dart';
import '../utils/codigo_clima.dart';

/// Lista con el pronóstico de los próximos días.
class ListaPronostico extends StatelessWidget {
  final List<PronosticoDia> dias;

  const ListaPronostico({super.key, required this.dias});

  static const List<String> _nombresDias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                'Pronóstico de ${dias.length} días',
                style: tema.textTheme.titleMedium,
              ),
            ),
            for (final dia in dias)
              ListTile(
                leading: Icon(
                  iconoClima(dia.codigoClima),
                  color: tema.colorScheme.primary,
                ),
                title: Text(_nombresDias[dia.fecha.weekday - 1]),
                subtitle: Text('Lluvia: ${dia.probabilidadLluvia} %'),
                trailing: Text(
                  '${dia.maxima.round()}° / ${dia.minima.round()}°',
                  style: tema.textTheme.titleMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
