class ConsultaBuro {
  final String id;
  final String asesorId;
  final String? clienteUserId;
  final String documento;
  final String? nombreCliente;
  final String? calificacionSbs;
  final int entidadesDeuda;
  final double deudaTotal;
  final double mayorDeuda;
  final int diasMayorMora;
  final String? interpretacion;
  final bool enListaNegra;
  final String? motivoBloqueo;
  final String? firmaPath;
  final bool consentimientoOk;
  final String createdAt;

  ConsultaBuro({
    required this.id, required this.asesorId, this.clienteUserId,
    required this.documento, this.nombreCliente,
    this.calificacionSbs, this.entidadesDeuda = 0, this.deudaTotal = 0,
    this.mayorDeuda = 0, this.diasMayorMora = 0, this.interpretacion,
    this.enListaNegra = false, this.motivoBloqueo,
    this.firmaPath, this.consentimientoOk = false, required this.createdAt,
  });

  String? get semaforo {
    if (enListaNegra) return 'rojo';
    switch (calificacionSbs) {
      case 'A': case 'B': return 'verde';
      case 'C': return 'ambar';
      case 'D': case 'E': return 'rojo';
      default: return null;
    }
  }

  String get resumen {
    if (enListaNegra) return 'BLOQUEADO: ${motivoBloqueo ?? "Lista de restricción"}';
    final parts = <String>[
      if (calificacionSbs != null) 'Calificación SBS: $calificacionSbs',
      'Deuda total: S/ ${deudaTotal.toStringAsFixed(0)}',
      '$entidadesDeuda entidades',
      if (diasMayorMora > 0) 'Mora máxima: $diasMayorMora días',
    ];
    return parts.join(' · ');
  }

  bool get puedeReutilizar {
    if (createdAt.isEmpty) return false;
    try {
      final fecha = DateTime.parse(createdAt);
      return fecha.difference(DateTime.now()).inDays.abs() <= 30;
    } catch (_) {
      return false;
    }
  }

  factory ConsultaBuro.fromJson(Map<String, dynamic> json) {
    return ConsultaBuro(
      id: json['id'] as String,
      asesorId: json['asesor_id'] as String,
      clienteUserId: json['cliente_user_id'] as String?,
      documento: json['documento'] as String? ?? '',
      nombreCliente: json['nombre_cliente'] as String?,
      calificacionSbs: json['calificacion_sbs'] as String?,
      entidadesDeuda: int.tryParse(json['entidades_deuda']?.toString() ?? '0') ?? 0,
      deudaTotal: double.tryParse(json['deuda_total']?.toString() ?? '0') ?? 0,
      mayorDeuda: double.tryParse(json['mayor_deuda']?.toString() ?? '0') ?? 0,
      diasMayorMora: int.tryParse(json['dias_mayor_mora']?.toString() ?? '0') ?? 0,
      interpretacion: json['interpretacion'] as String?,
      enListaNegra: json['en_lista_negra'] == true,
      motivoBloqueo: json['motivo_bloqueo'] as String?,
      firmaPath: json['firma_path'] as String?,
      consentimientoOk: json['consentimiento_ok'] == true,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}
