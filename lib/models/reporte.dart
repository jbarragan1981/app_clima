/// Reporte de un suceso adverso hecho por un usuario.
class Reporte {
  /// Lo asigna la base de datos; en `null` todavía no se ha guardado.
  final int? id;
  final String tipo;
  final String lugar;
  final String descripcion;
  final String nombre;
  final String telefono;
  final DateTime fecha;

  const Reporte({
    this.id,
    required this.tipo,
    required this.lugar,
    required this.descripcion,
    required this.nombre,
    required this.telefono,
    required this.fecha,
  });

  /// Crea el reporte a partir de una fila de la base de datos.
  factory Reporte.fromMap(Map<String, Object?> fila) {
    return Reporte(
      id: fila['id'] as int,
      tipo: fila['tipo'] as String,
      lugar: fila['lugar'] as String,
      descripcion: fila['descripcion'] as String,
      nombre: fila['nombre'] as String,
      telefono: fila['telefono'] as String,
      fecha: DateTime.parse(fila['fecha'] as String),
    );
  }

  /// Fila que se guarda en la base de datos.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'tipo': tipo,
      'lugar': lugar,
      'descripcion': descripcion,
      'nombre': nombre,
      'telefono': telefono,
      // En formato ISO 8601 el orden alfabético coincide con el de las fechas.
      'fecha': fecha.toIso8601String(),
    };
  }
}
