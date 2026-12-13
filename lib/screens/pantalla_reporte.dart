import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/reporte.dart';
import '../services/reportes_service.dart';
import '../utils/validaciones_reporte.dart';

/// Formulario para reportar un suceso adverso.
class PantallaReporte extends StatefulWidget {
  final ReportesService servicio;

  const PantallaReporte({super.key, required this.servicio});

  @override
  State<PantallaReporte> createState() => _PantallaReporteState();
}

class _PantallaReporteState extends State<PantallaReporte> {
  final _claveFormulario = GlobalKey<FormState>();
  final _lugar = TextEditingController();
  final _descripcion = TextEditingController();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  String? _tipo;
  bool _guardando = false;

  /// Tras el primer intento, los errores se actualizan mientras se escribe.
  AutovalidateMode _validacion = AutovalidateMode.disabled;

  @override
  void dispose() {
    _lugar.dispose();
    _descripcion.dispose();
    _nombre.dispose();
    _telefono.dispose();
    super.dispose();
  }

  /// Si todos los campos son correctos, guarda el reporte y cierra la pantalla.
  Future<void> _guardar() async {
    if (!_claveFormulario.currentState!.validate()) {
      setState(() => _validacion = AutovalidateMode.always);
      return;
    }

    setState(() => _guardando = true);
    final avisos = ScaffoldMessenger.of(context);

    try {
      await widget.servicio.guardar(
        Reporte(
          tipo: _tipo!,
          lugar: _lugar.text.trim(),
          descripcion: _descripcion.text.trim(),
          nombre: _nombre.text.trim(),
          telefono: _telefono.text.trim(),
          fecha: DateTime.now(),
        ),
      );
      if (!mounted) return;
      avisos.showSnackBar(const SnackBar(content: Text('Reporte guardado')));
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      // Los datos escritos se conservan para volver a intentarlo.
      setState(() => _guardando = false);
      avisos.showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar el reporte. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar suceso')),
      // Se usa una columna para que todos los campos existan al validar,
      // incluso los que quedan fuera de la pantalla.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _claveFormulario,
          autovalidateMode: _validacion,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              DropdownButtonFormField<String>(
                decoration: _decoracion('Tipo de suceso'),
                items: [
                  for (final tipo in tiposDeSuceso)
                    DropdownMenuItem(value: tipo, child: Text(tipo)),
                ],
                onChanged: (valor) => _tipo = valor,
                validator: validarTipo,
              ),
              TextFormField(
                controller: _lugar,
                decoration: _decoracion('Lugar o referencia'),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                validator: validarLugar,
              ),
              TextFormField(
                controller: _descripcion,
                decoration: _decoracion('Descripción'),
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                validator: validarDescripcion,
              ),
              TextFormField(
                controller: _nombre,
                decoration: _decoracion('Nombre'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 60,
                validator: validarNombre,
              ),
              TextFormField(
                controller: _telefono,
                decoration: _decoracion('Teléfono'),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: validarTelefono,
              ),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: const Icon(Icons.save),
                label: const Text('Guardar reporte'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoracion(String etiqueta) {
    return InputDecoration(
      labelText: etiqueta,
      border: const OutlineInputBorder(),
    );
  }
}
