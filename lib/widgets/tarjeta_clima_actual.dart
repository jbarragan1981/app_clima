import 'package:material_ui/material_ui.dart';

import '../models/clima.dart';
import '../utils/codigo_clima.dart';

/// Tarjeta con el clima actual y el resumen de hoy.
class TarjetaClimaActual extends StatelessWidget {
  final Clima clima;

  const TarjetaClimaActual({super.key, required this.clima});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              iconoClima(clima.codigoClima),
              size: 64,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              '${clima.temperatura.toStringAsFixed(1)} °C',
              style: tema.textTheme.displayMedium,
            ),
            Text(
              textoClima(clima.codigoClima),
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Dato(
                  etiqueta: 'Máxima',
                  valor: '${clima.maxima.toStringAsFixed(1)} °C',
                ),
                _Dato(
                  etiqueta: 'Mínima',
                  valor: '${clima.minima.toStringAsFixed(1)} °C',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Dato(
                  etiqueta: 'Precipitación',
                  valor: '${clima.precipitacion.toStringAsFixed(1)} mm',
                ),
                _Dato(
                  etiqueta: 'Prob. de lluvia',
                  valor: '${clima.probabilidadLluvia} %',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Par etiqueta y valor que se muestra dentro de la tarjeta.
class _Dato extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _Dato({required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      children: [
        Text(etiqueta, style: tema.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(valor, style: tema.textTheme.titleMedium),
      ],
    );
  }
}
