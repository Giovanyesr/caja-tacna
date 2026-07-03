class CarteraVencida {
  final String id;
  final String asesorId;
  final String clienteId;
  final String? creditoId;
  final String nombreCliente;
  final String? documento;
  final double montoOriginal;
  final double saldoVencido;
  final int diasMora;
  final String? fechaUltimoPago;
  final String? fechaVencimiento;
  final String? telefono;

  CarteraVencida({
    required this.id, required this.asesorId, required this.clienteId,
    this.creditoId, required this.nombreCliente, this.documento,
    required this.montoOriginal, required this.saldoVencido, required this.diasMora,
    this.fechaUltimoPago, this.fechaVencimiento, this.telefono,
  });

  String get semaforo {
    if (diasMora <= 30) return 'amarillo';
    if (diasMora <= 60) return 'naranja';
    return 'rojo';
  }

  String get urgencia {
    if (diasMora <= 30) return 'Seguimiento preventivo';
    if (diasMora <= 60) return 'Gestión prioritaria';
    return 'Recuperación urgente';
  }

  factory CarteraVencida.fromJson(Map<String, dynamic> json) {
    return CarteraVencida(
      id: json['id'] as String,
      asesorId: json['asesor_id'] as String,
      clienteId: json['cliente_id'] as String,
      creditoId: json['credito_id'] as String?,
      nombreCliente: json['nombre_cliente'] as String? ?? '',
      documento: json['documento'] as String?,
      montoOriginal: double.tryParse(json['monto_original']?.toString() ?? '0') ?? 0,
      saldoVencido: double.tryParse(json['saldo_vencido']?.toString() ?? '0') ?? 0,
      diasMora: int.tryParse(json['dias_mora']?.toString() ?? '0') ?? 0,
      fechaUltimoPago: json['fecha_ultimo_pago'] as String?,
      fechaVencimiento: json['fecha_vencimiento'] as String?,
      telefono: json['telefono'] as String?,
    );
  }
}

class GestionCobranza {
  final String id;
  final String carteraId;
  final String asesorId;
  final String tipoGestion;
  final String resultado;
  final double montoPagado;
  final String? fechaCompromiso;
  final double montoComprometido;
  final String? observaciones;
  final double? latitud;
  final double? longitud;
  final String createdAt;

  GestionCobranza({
    required this.id, required this.carteraId, required this.asesorId,
    required this.tipoGestion, required this.resultado,
    this.montoPagado = 0, this.fechaCompromiso, this.montoComprometido = 0,
    this.observaciones, this.latitud, this.longitud, required this.createdAt,
  });

  String get tipoLabel {
    switch (tipoGestion) {
      case 'visita': return 'Visita';
      case 'llamada': return 'Llamada';
      case 'mensaje': return 'Mensaje';
      default: return tipoGestion;
    }
  }

  String get resultadoLabel {
    switch (resultado) {
      case 'compromiso_pago': return 'Compromiso de pago';
      case 'pago_parcial': return 'Pago parcial';
      case 'sin_contacto': return 'Sin contacto';
      case 'se_niega_pagar': return 'Se niega a pagar';
      default: return resultado;
    }
  }

  factory GestionCobranza.fromJson(Map<String, dynamic> json) {
    return GestionCobranza(
      id: json['id'] as String,
      carteraId: json['cartera_id'] as String,
      asesorId: json['asesor_id'] as String,
      tipoGestion: json['tipo_gestion'] as String? ?? '',
      resultado: json['resultado'] as String? ?? '',
      montoPagado: double.tryParse(json['monto_pagado']?.toString() ?? '0') ?? 0,
      fechaCompromiso: json['fecha_compromiso'] as String?,
      montoComprometido: double.tryParse(json['monto_comprometido']?.toString() ?? '0') ?? 0,
      observaciones: json['observaciones'] as String?,
      latitud: double.tryParse(json['latitud']?.toString() ?? ''),
      longitud: double.tryParse(json['longitud']?.toString() ?? ''),
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}
