class ClienteVisita {
  final String? id;
  final String? solicitudId;
  final String? clienteUserId;
  final String nombre;
  final String tipoGestion;
  final String estado;
  final String? tipoNegocio;
  final String? zonaNegocio;
  final double? latitud;
  final double? longitud;
  final String? distrito;
  final String? referencia;
  final double? montoEstimado;
  final String? horaSugerida;
  final double? scoreObtenido;

  ClienteVisita({
    this.id,
    this.solicitudId,
    this.clienteUserId,
    required this.nombre,
    required this.tipoGestion,
    required this.estado,
    this.tipoNegocio,
    this.zonaNegocio,
    this.latitud,
    this.longitud,
    this.distrito,
    this.referencia,
    this.montoEstimado,
    this.horaSugerida,
    this.scoreObtenido,
  });

  factory ClienteVisita.fromJson(Map<String, dynamic> json) {
    return ClienteVisita(
      id: json['id'] as String?,
      solicitudId: json['solicitud_id'] as String?,
      clienteUserId: json['cliente_user_id'] as String?,
      nombre: (json['cliente_nombre'] as String?) ?? 'Sin nombre',
      tipoGestion: _mapTipoVisita(json['tipo_visita'] as String?),
      estado: _mapEstado(json['estado_ruta'] as String?),
      tipoNegocio: json['tipo_negocio'] as String?,
      zonaNegocio: json['zona_negocio'] as String?,
      latitud: json['latitud_cliente'] != null
          ? double.tryParse(json['latitud_cliente'].toString())
          : null,
      longitud: json['longitud_cliente'] != null
          ? double.tryParse(json['longitud_cliente'].toString())
          : null,
      distrito: json['distrito'] as String?,
      referencia: json['referencia_dir'] as String?,
      montoEstimado: json['monto_estimado'] != null
          ? double.tryParse(json['monto_estimado'].toString())
          : null,
      horaSugerida: json['hora_sugerida'] as String?,
      scoreObtenido: json['score_obtenido'] != null
          ? double.tryParse(json['score_obtenido'].toString())
          : null,
    );
  }

  static String _mapTipoVisita(String? tipo) {
    switch (tipo) {
      case 'renovacion': return 'Renovación';
      case 'prospeccion': return 'Nuevo';
      case 'seguimiento': return 'Seguimiento';
      case 'cobranza': return 'Cobranza';
      default: return tipo ?? 'Sin tipo';
    }
  }

  static String _mapEstado(String? estado) {
    switch (estado) {
      case 'visitado': return 'Visitado';
      case 'pendiente': return 'Pendiente';
      case 'en_ruta': return 'En ruta';
      case 'reagendar': return 'Reagendado';
      case 'cancelado': return 'Cancelado';
      default: return estado ?? 'Pendiente';
    }
  }
}
