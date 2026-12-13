import 'package:material_ui/material_ui.dart';

import '../models/clima.dart';
import '../models/pronostico_dia.dart';
import '../services/clima_service.dart';
import '../widgets/alerta_lluvia.dart';
import '../widgets/lista_pronostico.dart';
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
  List<PronosticoDia> _pronostico = [];
  String? _error;
  String? _errorActualizacion;
  DateTime? _ultimaActualizacion;

  @override
  void initState() {
    super.initState();
    _cargarClima();
  }

  /// Consulta el servicio y actualiza el estado de la pantalla.
  /// Con [mostrarCarga] en falso se conservan los datos en pantalla mientras
  /// se consulta (se usa al deslizar para refrescar).
  Future<void> _cargarClima({bool mostrarCarga = true}) async {
    setState(() {
      _cargando = mostrarCarga;
      _error = null;
      _errorActualizacion = null;
    });

    try {
      final (clima, pronostico) = await _servicio.obtenerClimaYPronostico();
      if (!mounted) return;
      setState(() {
        _clima = clima;
        _pronostico = pronostico;
        _ultimaActualizacion = DateTime.now();
        _cargando = false;
      });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          if (_clima != null) {
            _errorActualizacion =
                'No se pudo actualizar el clima. '
                'Se muestran los últimos datos disponibles.';
          } else {
            _error =
                'No se pudo obtener el clima. Revisa tu conexión '
                'a internet e inténtalo de nuevo.';
          }

          _cargando = false;
        });
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Clima Guayaquil'),
            if (_ultimaActualizacion != null)
              Text(
                'Actualizado a las ${_formatearHora(_ultimaActualizacion!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      body: _construirCuerpo(context),
    );
  }

  /// Devuelve la hora en formato HH:mm.
  String _formatearHora(DateTime fecha) {
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  Widget _construirCuerpo(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return VistaError(mensaje: _error!, onReintentar: _cargarClima);
    }

    return RefreshIndicator(
      onRefresh: () => _cargarClima(mostrarCarga: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_errorActualizacion != null)
          Card(
            color: Colors.orange.shade100,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off,
                    color: Colors.deepOrange,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _errorActualizacion!,
                      style: const TextStyle(
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AlertaLluvia(probabilidad: _clima!.probabilidadLluvia),
          TarjetaClimaActual(clima: _clima!),
          const SizedBox(height: 16),
          ListaPronostico(dias: _pronostico),
        ],
      ),
    );
  }
}
