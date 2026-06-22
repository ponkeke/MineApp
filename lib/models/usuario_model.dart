class UsuarioModel {
  final String? id;
  final String nombre;
  final String correo;
  final String rol;
  final DateTime? fechaRegistro;

  UsuarioModel({
    this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    this.fechaRegistro,
  });

  UsuarioModel copyWith({
    String? id,
    String? nombre,
    String? correo,
    String? rol,
    DateTime? fechaRegistro,
  }) {
    return UsuarioModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      rol: rol ?? this.rol,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'correo': correo,
      'rol': rol,
      'fechaRegistro': fechaRegistro,
    };
  }

  factory UsuarioModel.fromMap(Map<String, dynamic> map, String? docId) {
    return UsuarioModel(
      id: docId,
      nombre: map['nombre'] as String? ?? '',
      correo: map['correo'] as String? ?? '',
      rol: map['rol'] as String? ?? 'cliente',
      fechaRegistro: (map['fechaRegistro'] as dynamic)?.toDate(),
    );
  }
}
