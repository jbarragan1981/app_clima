/// Reglas del formulario de reporte. Cada función devuelve el mensaje de error,
/// o `null` si el valor es correcto.
library;

/// Sucesos que se pueden reportar.
const tiposDeSuceso = [
  'Inundación',
  'Lluvia intensa',
  'Tormenta eléctrica',
  'Deslizamiento',
  'Caída de árbol o poste',
  'Otro',
];

const minimoDescripcion = 10;

String? validarTipo(String? valor) {
  if (valor == null) return 'Elige el tipo de suceso';
  return null;
}

String? validarLugar(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'Escribe el lugar o una referencia';
  }
  return null;
}

String? validarDescripcion(String? valor) {
  if (valor == null || valor.trim().length < minimoDescripcion) {
    return 'Describe lo ocurrido (mínimo $minimoDescripcion caracteres)';
  }
  return null;
}

String? validarNombre(String? valor) {
  if (valor == null || valor.trim().isEmpty) return 'Escribe tu nombre';
  return null;
}

String? validarTelefono(String? valor) {
  if (valor == null || !RegExp(r'^\d{7,10}$').hasMatch(valor.trim())) {
    return 'Escribe un teléfono de 7 a 10 dígitos';
  }
  return null;
}
