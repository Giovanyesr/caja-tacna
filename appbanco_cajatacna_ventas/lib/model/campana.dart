class Campana {
  final String id;
  final String asesorId;
  final String? clienteUserId;
  final String tipoCampana;
  final double montoOfertado;
  final String? producto;
  final double? tasaOfertada;
  final bool activa;
  final String fechaVencimiento;
  final bool gestionada;
  final String? observaciones;
  final String createdAt;
  final String? clienteNombre;

  Campana({
    required this.id, required this.asesorId, this.clienteUserId,
    required this.tipoCampana, required this.montoOfertado,
    this.producto, this.tasaOfertada, required this.activa,
    required this.fechaVencimiento, this.gestionada = false,
    this.observaciones, required this.createdAt, this.clienteNombre,
  });

  String get tipoLabel {
    switch (tipoCampana) {
      case 'renovacion': return 'Renovación';
      case 'ampliacion': return 'Ampliación';
      case 'producto_paralelo': return 'Producto Paralelo';
      default: return tipoCampana;
    }
  }

  int get diasRestantes {
    try {
      final venc = DateTime.parse(fechaVencimiento);
      return venc.difference(DateTime.now()).inDays;
    } catch (_) {
      return 0;
    }
  }

  factory Campana.fromJson(Map<String, dynamic> json) {
    return Campana(
      id: json['id'] as String,
      asesorId: json['asesor_id'] as String,
      clienteUserId: json['cliente_user_id'] as String?,
      tipoCampana: json['tipo_campana'] as String? ?? 'renovacion',
      montoOfertado: double.tryParse(json['monto_ofertado']?.toString() ?? '0') ?? 0,
      producto: json['producto'] as String?,
      tasaOfertada: json['tasa_ofertada'] != null
          ? double.tryParse(json['tasa_ofertada'].toString())
          : null,
      activa: json['activa'] == true,
      fechaVencimiento: json['fecha_vencimiento'] as String? ?? '',
      gestionada: json['gestionada'] == true,
      observaciones: json['observaciones'] as String?,
      createdAt: json['created_at'] as String? ?? '',
      clienteNombre: json['cliente_nombre'] as String?,
    );
  }
}
