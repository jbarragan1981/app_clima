import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/clima.dart';
import '../models/pronostico_dia.dart';
import '../services/clima_service.dart';
import '../services/preferencias_service.dart';
import '../services/reportes_service.dart';
import '../services/ubicacion_service.dart';
import '../widgets/alerta_lluvia.dart';
import '../widgets/lista_pronostico.dart';
import '../widgets/tarjeta_clima_actual.dart';
import '../widgets/vista_error.dart';
import 'pantalla_lista_reportes.dart';
import 'pantalla_reporte.dart';

/// Pantalla principal: consulta el clima y muestra el estado correspondiente.
class PantallaClima extends StatefulWidget {
  /// Los servicios se pueden reemplazar para probar la pantalla.
  final ClimaService? servicio;
  final UbicacionService? ubicacionService;
  final PreferenciasService? preferenciasService;
  final ReportesService? reportesService;

  const PantallaClima({
    super.key,
    this.servicio,
    this.ubicacionService,
    this.preferenciasService,
    this.reportesService,
  });

  @override
  State<PantallaClima> createState() => _PantallaClimaState();
}

class _PantallaClimaState extends State<PantallaClima> {
  late final ClimaService _servicio = widget.servicio ?? ClimaService();
  late final UbicacionService _ubicacionService =
      widget.ubicacionService ?? UbicacionService();
  late final PreferenciasService _preferenciasService =
      widget.preferenciasService ?? PreferenciasService();
  late final ReportesService _reportesService =
      widget.reportesService ?? ReportesService();

  /// Coordenadas del lugar que se muestra; en `null` es Guayaquil.
  (double, double)? _coordenadas;
  bool _buscandoUbicacion = false;

  bool _cargando = true;
  Clima? _clima;
  List<PronosticoDia> _pronostico = [];
  String? _error;
  String? _errorActualizacion;
  DateTime? _ultimaActualizacion;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  /// Recupera la ubicación guardada y consulta el clima de ese lugar.
  Future<void> _iniciar() async {
    final guardada = await _preferenciasService.leerUbicacion();
    if (!mounted) return;
    _coordenadas = guardada;
    await _cargarClima();
  }

  /// Consulta el servicio y actualiza el estado de la pantalla.
  /// Con [mostrarCarga] en falso se conservan los datos en pantalla mientras
  /// se consulta (se usa al deslizar para refrescar).
  Future<void> _cargarClima({bool mostrarCarga = true}) async {
    final lugar = _coordenadas;
    setState(() {
      _cargando = mostrarCarga;
      _error = null;
      _errorActualizacion = null;
    });

    try {
      final (clima, pronostico) = await _servicio.obtenerClimaYPronostico(
        latitud: lugar?.$1,
        longitud: lugar?.$2,
      );
      // Si mientras tanto se cambió de lugar, esta respuesta ya no sirve.
      if (!mounted || lugar != _coordenadas) return;
      setState(() {
        _clima = clima;
        _pronostico = pronostico;
        _ultimaActualizacion = DateTime.now();
        _cargando = false;
      });
    } catch (e) {
      if (!mounted || lugar != _coordenadas) return;

      setState(() {
        if (_clima != null) {
          _errorActualizacion =
              'No se pudo actualizar el clima. '
              'Se muestran los últimos datos disponibles.';
        } else {
          _error =
              'No se pudo obtener el clima. '
              'Revisa tu conexión a internet e inténtalo de nuevo.';
        }

        _cargando = false;
      });
    }
  }

  /// Busca la posición del dispositivo y muestra el clima de ese lugar.
  Future<void> _usarMiUbicacion() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _buscandoUbicacion = true);

    try {
      final coordenadas = await _ubicacionService.obtenerUbicacion();
      if (!mounted) return;
      _cambiarLugar(coordenadas);
    } on UbicacionException catch (e) {
      if (mounted) _avisarErrorUbicacion(e);
    } catch (_) {
      if (mounted) {
        _avisarErrorUbicacion(
          const UbicacionException(MotivoUbicacion.sinSenal),
        );
      }
    } finally {
      if (mounted) setState(() => _buscandoUbicacion = false);
    }
  }

  /// Cambia el lugar mostrado; con `null` vuelve a Guayaquil.
  void _cambiarLugar((double, double)? coordenadas) {
    setState(() {
      _coordenadas = coordenadas;
      _ultimaActualizacion = null;
      // Los datos del lugar anterior no sirven para el nuevo.
      _clima = null;
      _pronostico = [];
    });
    _preferenciasService.guardarUbicacion(coordenadas);
    _cargarClima();
  }

  /// Muestra el problema sin quitar los datos que ya están en pantalla.
  void _avisarErrorUbicacion(UbicacionException error) {
    // En la web no se pueden abrir los ajustes desde la app.
    final ofrecerAjustes = error.seResuelveEnAjustes && !kIsWeb;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.mensaje),
        duration: const Duration(seconds: 8),
        persist: false,
        action: ofrecerAjustes
            ? SnackBarAction(
                label: 'Abrir ajustes',
                onPressed: () => _ubicacionService.abrirAjustes(error.motivo),
              )
            : null,
      ),
    );
  }

  /// Abre otra pantalla encima de la del clima.
  void _abrir(Widget pantalla) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final enGuayaquil = _coordenadas == null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(enGuayaquil ? 'Clima Guayaquil' : 'Clima en mi ubicación'),
            if (_ultimaActualizacion != null)
              Text(
                _construirSubtitulo(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        // La base de datos no está disponible en la web.
        actions: kIsWeb
            ? null
            : [
                IconButton(
                  tooltip: 'Reportar suceso',
                  icon: const Icon(Icons.add_alert),
                  onPressed: () =>
                      _abrir(PantallaReporte(servicio: _reportesService)),
                ),
                IconButton(
                  tooltip: 'Reportes guardados',
                  icon: const Icon(Icons.list_alt),
                  onPressed: () =>
                      _abrir(PantallaListaReportes(servicio: _reportesService)),
                ),
              ],
      ),
      body: _construirCuerpo(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _cargando || _buscandoUbicacion
            ? null
            : enGuayaquil
            ? _usarMiUbicacion
            : () => _cambiarLugar(null),
        icon: _buscandoUbicacion
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(enGuayaquil ? Icons.my_location : Icons.location_city),
        label: Text(enGuayaquil ? 'Mi ubicación' : 'Guayaquil'),
      ),
    );
  }

  /// Hora de actualización y, fuera de Guayaquil, las coordenadas.
  String _construirSubtitulo() {
    final hora = 'Actualizado a las ${_formatearHora(_ultimaActualizacion!)}';
    final lugar = _coordenadas;
    if (lugar == null) return hora;
    return '$hora · ${lugar.$1.toStringAsFixed(2)}, ${lugar.$2.toStringAsFixed(2)}';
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
        // El margen inferior evita que el botón tape el último día.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          if (_errorActualizacion != null)
            Card(
              color: Colors.orange.shade100,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off, color: Colors.deepOrange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorActualizacion!,
                        style: const TextStyle(color: Colors.black87),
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
