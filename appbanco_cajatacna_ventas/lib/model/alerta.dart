class Alerta {
  final String id;
  final String asesorId;
  final String? clienteUserId;
  final String tipoAlerta;
  final String mensaje;
  final String nivel;
  final bool leida;
  final String createdAt;

  Alerta({
    required this.id, required this.asesorId, this.clienteUserId,
    required this.tipoAlerta, required this.mensaje,
    required this.nivel, this.leida = false, required this.createdAt,
  });

  String get nivelLabel {
    switch (nivel) {
      case 'danger': return 'Peligro';
      case 'warning': return 'Advertencia';
      default: return 'Información';
    }
  }

  factory Alerta.fromJson(Map<String, dynamic> json) {
    return Alerta(
      id: json['id'] as String,
      asesorId: json['asesor_id'] as String,
      clienteUserId: json['cliente_user_id'] as String?,
      tipoAlerta: json['tipo_alerta'] as String? ?? 'info',
      mensaje: json['mensaje'] as String? ?? '',
      nivel: json['nivel'] as String? ?? 'info',
      leida: json['leida'] == true,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}
