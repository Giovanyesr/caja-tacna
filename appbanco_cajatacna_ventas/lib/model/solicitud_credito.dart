import 'dart:math' as math;

class SolicitudCredito {
  final String id;
  final String asesorId;
  final String? fichaId;

  final String nombres;
  final String apellidos;
  final String? documento;
  final String? fechaNacimiento;
  final String? estadoCivil;
  final String? gradoInstruccion;
  final String? telefono;
  final String? correo;

  final String? tipoNegocio;
  final String? nombreNegocio;
  final String? direccionNegocio;
  final int antiguedadAnos;
  final int antiguedadMeses;
  final double ingresosEstimados;
  final double gastosMensuales;
  final double patrimonioEstimado;
  final String? destinoCredito;
  final String? actividadEconomica;

  final double montoSolicitado;
  final int plazoMeses;
  final String moneda;
  final String tipoCuota;
  final String garantia;

  final double tasaMensual;
  final double cuotaEstimada;
  final double totalPagar;
  final double costoFinanciero;

  final String? firmaClientePath;
  final bool datosVeraces;

  final int pasoAlcanzado;
  final String estado;
  final String? numeroExpediente;
  final bool pendienteSync;
  final String? observaciones;
  final String createdAt;

  SolicitudCredito({
    required this.id, required this.asesorId, this.fichaId,
    required this.nombres, required this.apellidos,
    this.documento, this.fechaNacimiento, this.estadoCivil, this.gradoInstruccion,
    this.telefono, this.correo,
    this.tipoNegocio, this.nombreNegocio, this.direccionNegocio,
    this.antiguedadAnos = 0, this.antiguedadMeses = 0,
    this.ingresosEstimados = 0, this.gastosMensuales = 0, this.patrimonioEstimado = 0,
    this.destinoCredito, this.actividadEconomica,
    this.montoSolicitado = 0, this.plazoMeses = 12,
    this.moneda = 'PEN', this.tipoCuota = 'mensual', this.garantia = 'sin_garantia',
    this.tasaMensual = 1.8, this.cuotaEstimada = 0, this.totalPagar = 0, this.costoFinanciero = 0,
    this.firmaClientePath, this.datosVeraces = false,
    this.pasoAlcanzado = 1, required this.estado, this.numeroExpediente,
    this.pendienteSync = false, this.observaciones, required this.createdAt,
  });

  String get nombreCompleto => '$nombres $apellidos';

  String get estadoLabel {
    switch (estado) {
      case 'borrador': return 'Borrador';
      case 'pendiente_envio': return 'Pendiente de envío';
      case 'enviado': return 'Enviado';
      case 'recibido_comite': return 'Recibido en comité';
      case 'en_comite': return 'En comité';
      case 'en_evaluacion': return 'En evaluación';
      case 'aprobado': return 'Aprobado';
      case 'condicionado': return 'Condicionado';
      case 'rechazado': return 'Rechazado';
      case 'desembolsado': return 'Desembolsado';
      default: return estado;
    }
  }

  factory SolicitudCredito.fromJson(Map<String, dynamic> json) {
    return SolicitudCredito(
      id: json['id'] as String,
      asesorId: json['asesor_id'] as String,
      fichaId: json['ficha_id'] as String?,
      nombres: json['nombres'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      documento: json['documento'] as String?,
      fechaNacimiento: json['fecha_nacimiento'] as String?,
      estadoCivil: json['estado_civil'] as String?,
      gradoInstruccion: json['grado_instruccion'] as String?,
      telefono: json['telefono'] as String?,
      correo: json['correo'] as String?,
      tipoNegocio: json['tipo_negocio'] as String?,
      nombreNegocio: json['nombre_negocio'] as String?,
      direccionNegocio: json['direccion_negocio'] as String?,
      antiguedadAnos: int.tryParse(json['antiguedad_anos']?.toString() ?? '0') ?? 0,
      antiguedadMeses: int.tryParse(json['antiguedad_meses']?.toString() ?? '0') ?? 0,
      ingresosEstimados: double.tryParse(json['ingresos_estimados']?.toString() ?? '0') ?? 0,
      gastosMensuales: double.tryParse(json['gastos_mensuales']?.toString() ?? '0') ?? 0,
      patrimonioEstimado: double.tryParse(json['patrimonio_estimado']?.toString() ?? '0') ?? 0,
      destinoCredito: json['destino_credito'] as String?,
      actividadEconomica: json['actividad_economica'] as String?,
      montoSolicitado: double.tryParse(json['monto_solicitado']?.toString() ?? '0') ?? 0,
      plazoMeses: int.tryParse(json['plazo_meses']?.toString() ?? '12') ?? 12,
      moneda: json['moneda'] as String? ?? 'PEN',
      tipoCuota: json['tipo_cuota'] as String? ?? 'mensual',
      garantia: json['garantia'] as String? ?? 'sin_garantia',
      tasaMensual: double.tryParse(json['tasa_mensual']?.toString() ?? '1.8') ?? 1.8,
      cuotaEstimada: double.tryParse(json['cuota_estimada']?.toString() ?? '0') ?? 0,
      totalPagar: double.tryParse(json['total_pagar']?.toString() ?? '0') ?? 0,
      costoFinanciero: double.tryParse(json['costo_financiero']?.toString() ?? '0') ?? 0,
      firmaClientePath: json['firma_cliente_path'] as String?,
      datosVeraces: json['datos_veraces'] == true,
      pasoAlcanzado: int.tryParse(json['paso_alcanzado']?.toString() ?? '1') ?? 1,
      estado: json['estado'] as String? ?? 'borrador',
      numeroExpediente: json['numero_expediente'] as String?,
      pendienteSync: json['pendiente_sync'] == true,
      observaciones: json['observaciones'] as String?,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombres': nombres,
      'apellidos': apellidos,
      'documento': documento,
      'fecha_nacimiento': fechaNacimiento,
      'estado_civil': estadoCivil,
      'grado_instruccion': gradoInstruccion,
      'telefono': telefono,
      'correo': correo,
      'tipo_negocio': tipoNegocio,
      'nombre_negocio': nombreNegocio,
      'direccion_negocio': direccionNegocio,
      'antiguedad_anos': antiguedadAnos,
      'antiguedad_meses': antiguedadMeses,
      'ingresos_estimados': ingresosEstimados,
      'gastos_mensuales': gastosMensuales,
      'patrimonio_estimado': patrimonioEstimado,
      'destino_credito': destinoCredito,
      'actividad_economica': actividadEconomica,
      'monto_solicitado': montoSolicitado,
      'plazo_meses': plazoMeses,
      'moneda': moneda,
      'tipo_cuota': tipoCuota,
      'garantia': garantia,
      'tasa_mensual': tasaMensual,
      'cuota_estimada': cuotaEstimada,
      'total_pagar': totalPagar,
      'costo_financiero': costoFinanciero,
      'firma_cliente_path': firmaClientePath,
      'datos_veraces': datosVeraces,
      'paso_alcanzado': pasoAlcanzado,
      'estado': estado,
      'pendiente_sync': pendienteSync,
      'observaciones': observaciones,
    };
  }
}

class SimuladorCredito {
  static const double tea = 0.4092;

  static double calcularTasaMensual() {
    return math.pow(1 + tea, 1 / 12) - 1;
  }

  static double calcularCuota(double monto, int plazo, {double? tasaMensual}) {
    final tem = tasaMensual ?? calcularTasaMensual();
    if (tem <= 0 || plazo <= 0) return 0;
    final potencia = math.pow(1 + tem, -plazo);
    return monto * tem / (1 - potencia);
  }

  static Map<String, double> simular(double monto, int plazo) {
    final tem = calcularTasaMensual();
    final cuota = calcularCuota(monto, plazo, tasaMensual: tem);
    final total = cuota * plazo;
    final costo = total - monto;
    return {
      'cuota': cuota,
      'total_pagar': total,
      'costo_financiero': costo,
      'tea': tea * 100,
      'tem': tem * 100,
    };
  }
}
