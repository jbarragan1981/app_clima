import 'package:material_ui/material_ui.dart';

/// Aviso según la probabilidad de lluvia del día.
/// Roja desde 70 %, ámbar entre 40 % y 69 %, y no se muestra si es menor a 40 %.
class AlertaLluvia extends StatelessWidget {
  final int probabilidad;

  const AlertaLluvia({super.key, required this.probabilidad});

  @override
  Widget build(BuildContext context) {
    if (probabilidad < 40) {
      return const SizedBox.shrink();
    }

    final esAlta = probabilidad >= 70;
    final colorFondo = esAlta ? Colors.red.shade700 : Colors.amber.shade300;
    final colorTexto = esAlta ? Colors.white : Colors.black87;
    final mensaje = esAlta
        ? 'Alta probabilidad de lluvia hoy. Lleva paraguas y evita zonas que se inundan.'
        : 'Posibles lluvias hoy.';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: colorFondo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: colorTexto),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  mensaje,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorTexto,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
