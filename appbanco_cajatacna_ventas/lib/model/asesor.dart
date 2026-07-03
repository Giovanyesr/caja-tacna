class Asesor {
  final String id;
  final String nombre;
  final String email;
  final String rol;
  final String? codigoAsesor;
  final String? especialidad;
  final String? zonaAsignada;
  final String? agencia;
  final String? agenciaId;

  Asesor({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    this.codigoAsesor,
    this.especialidad,
    this.zonaAsignada,
    this.agencia,
    this.agenciaId,
  });

  bool get esSupervisor => rol == 'supervisor' || rol == 'administrador';

  factory Asesor.fromJson(Map<String, dynamic> json) {
    return Asesor(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      email: json['email'] as String,
      rol: json['rol'] as String? ?? 'asesor',
      codigoAsesor: json['codigo_asesor'] as String?,
      especialidad: json['especialidad'] as String?,
      zonaAsignada: json['zona_asignada'] as String?,
      agencia: json['agencia'] as String?,
      agenciaId: json['agencia_id'] as String?,
    );
  }
}
