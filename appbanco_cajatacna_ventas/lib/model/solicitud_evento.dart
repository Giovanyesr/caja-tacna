class SolicitudEvento {
  final String id;
  final String solicitudId;
  final String? estadoAnterior;
  final String estadoNuevo;
  final String? descripcion;
  final String responsable;
  final String createdAt;

  SolicitudEvento({
    required this.id, required this.solicitudId,
    this.estadoAnterior, required this.estadoNuevo,
    this.descripcion, required this.responsable, required this.createdAt,
  });

  String get estadoNuevoLabel {
    switch (estadoNuevo) {
      case 'borrador': return 'Borrador';
      case 'enviado': return 'Enviado';
      case 'recibido_comite': return 'Recibido en comité';
      case 'en_comite': return 'En comité';
      case 'en_evaluacion': return 'En evaluación';
      case 'aprobado': return 'Aprobado';
      case 'condicionado': return 'Condicionado';
      case 'rechazado': return 'Rechazado';
      case 'desembolsado': return 'Desembolsado';
      default: return estadoNuevo;
    }
  }

  factory SolicitudEvento.fromJson(Map<String, dynamic> json) {
    return SolicitudEvento(
      id: json['id'] as String,
      solicitudId: json['solicitud_id'] as String,
      estadoAnterior: json['estado_anterior'] as String?,
      estadoNuevo: json['estado_nuevo'] as String,
      descripcion: json['descripcion'] as String?,
      responsable: json['responsable'] as String? ?? 'Sistema',
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class NotaInterna {
  final String id;
  final String solicitudId;
  final String asesorId;
  final String contenido;
  final String createdAt;

  NotaInterna({
    required this.id, required this.solicitudId, required this.asesorId,
    required this.contenido, required this.createdAt,
  });

  factory NotaInterna.fromJson(Map<String, dynamic> json) {
    return NotaInterna(
      id: json['id'] as String,
      solicitudId: json['solicitud_id'] as String,
      asesorId: json['asesor_id'] as String,
      contenido: json['contenido'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}
