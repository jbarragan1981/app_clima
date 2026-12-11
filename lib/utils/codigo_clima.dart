import 'package:material_ui/material_ui.dart';

/// Devuelve el texto en español que describe un código de clima WMO.
String textoClima(int codigo) {
  switch (codigo) {
    case 0:
      return 'Despejado';
    case 1:
    case 2:
      return 'Parcialmente nublado';
    case 3:
      return 'Nublado';
    case 45:
    case 48:
      return 'Niebla';
    case 51:
    case 53:
    case 55:
    case 56:
    case 57:
      return 'Llovizna';
    case 61:
    case 63:
    case 65:
    case 66:
    case 67:
      return 'Lluvia';
    case 80:
    case 81:
    case 82:
      return 'Chubascos';
    case 95:
    case 96:
    case 99:
      return 'Tormenta';
    default:
      return 'Desconocido';
  }
}

/// Devuelve el ícono que representa un código de clima WMO.
IconData iconoClima(int codigo) {
  switch (codigo) {
    case 0:
      return Icons.wb_sunny;
    case 1:
    case 2:
      return Icons.wb_cloudy;
    case 3:
      return Icons.cloud;
    case 45:
    case 48:
      return Icons.foggy;
    case 51:
    case 53:
    case 55:
    case 56:
    case 57:
      return Icons.grain;
    case 61:
    case 63:
    case 65:
    case 66:
    case 67:
      return Icons.water_drop;
    case 80:
    case 81:
    case 82:
      return Icons.umbrella;
    case 95:
    case 96:
    case 99:
      return Icons.thunderstorm;
    default:
      return Icons.help_outline;
  }
}
