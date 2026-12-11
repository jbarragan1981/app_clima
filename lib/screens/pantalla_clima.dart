import 'package:material_ui/material_ui.dart';

import '../models/clima.dart';
import '../services/clima_service.dart';
import '../widgets/alerta_lluvia.dart';
import '../widgets/tarjeta_clima_actual.dart';
import '../widgets/vista_error.dart';

/// Pantalla principal: consulta el clima y muestra el estado correspondiente.
class PantallaClima extends StatefulWidget {
  const PantallaClima({super.key});

  @override
  State<PantallaClima> createState() => _PantallaClimaState();
}

class _PantallaClimaState extends State<PantallaClima> {
  final ClimaService _servicio = ClimaService();

  bool _cargando = true;
  Clima? _clima;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarClima();
  }

  /// Consulta el servicio y actualiza el estado de la pantalla.
  Future<void> _cargarClima() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final clima = await _servicio.obtenerClima();
      if (!mounted) return;
      setState(() {
        _clima = clima;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'No se pudo obtener el clima. Revisa tu conexión a internet e inténtalo de nuevo.';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clima Guayaquil')),
      body: _construirCuerpo(context),
    );
  }

  Widget _construirCuerpo(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return VistaError(mensaje: _error!, onReintentar: _cargarClima);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AlertaLluvia(probabilidad: _clima!.probabilidadLluvia),
        TarjetaClimaActual(clima: _clima!),
      ],
    );
  }
}
