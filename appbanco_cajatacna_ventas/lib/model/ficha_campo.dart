class FichaCampo {
  final String id;
  final String asesorId;
  final String? clienteUserId;
  final String? prospectoNombre;
  final String? prospectoDni;
  final String? prospectoTelefono;
  final double? latitud;
  final double? longitud;
  final String? distrito;
  final String? provincia;
  final String? departamento;
  final String? direccion;
  final String? referencia;
  final String? tipoCliente;
  final String tipoVisita;
  final String? negocioNombre;
  final String? negocioRubro;
  final double ingresoDeclarado;
  final double gastoDeclarado;
  final double patrimonio;
  final double activos;
  final double pasivos;
  final String? fotoDniPath;
  final String? fotoNegocioPath;
  final String estadoFicha;
  final double scoreObtenido;
  final double montoSolicitado;
  final String? observaciones;
  final bool creadaOffline;
  final String? sincronizadaAt;
  final String createdAt;
  final String? asesorNombre;
  final String? clienteNombre;
  final double? score;
  final String? segmento;
  final String? recomendacion;
  final double? montoMaxSugerido;

  FichaCampo({
    required this.id, required this.asesorId,
    this.clienteUserId, this.prospectoNombre, this.prospectoDni, this.prospectoTelefono,
    this.latitud, this.longitud, this.distrito, this.provincia, this.departamento,
    this.direccion, this.referencia, this.tipoCliente,
    required this.tipoVisita, this.negocioNombre, this.negocioRubro,
    this.ingresoDeclarado = 0, this.gastoDeclarado = 0,
    this.patrimonio = 0, this.activos = 0, this.pasivos = 0,
    this.fotoDniPath, this.fotoNegocioPath,
    required this.estadoFicha, this.scoreObtenido = 0, this.montoSolicitado = 0,
    this.observaciones, this.creadaOffline = false,
    this.sincronizadaAt, required this.createdAt,
    this.asesorNombre, this.clienteNombre,
    this.score, this.segmento, this.recomendacion, this.montoMaxSugerido,
  });

  String get nombreCliente => clienteNombre ?? prospectoNombre ?? 'Prospecto sin nombre';

  String get tipoVisitaLabel {
    switch (tipoVisita) {
      case 'prospeccion': return 'Prospección';
      case 'renovacion': return 'Renovación';
      case 'seguimiento': return 'Seguimiento';
      case 'cobranza': return 'Cobranza';
      default: return tipoVisita;
    }
  }

  String get estadoLabel {
    switch (estadoFicha) {
      case 'borrador': return 'Borrador';
      case 'completada': return 'Completada';
      case 'sincronizada': return 'Sincronizada';
      case 'rechazada': return 'Rechazada';
      default: return estadoFicha;
    }
  }

  String get scoreLabel {
    if (scoreObtenido <= 0) return 'Sin score';
    if (scoreObtenido >= 85) return 'Excelente';
    if (scoreObtenido >= 70) return 'Bueno';
    if (scoreObtenido >= 50) return 'Regular';
    return 'Bajo';
  }

  factory FichaCampo.fromJson(Map<String, dynamic> json) {
    return FichaCampo(
      id: json['id'] as String,
      asesorId: json['asesor_id'] as String,
      clienteUserId: json['cliente_user_id'] as String?,
      prospectoNombre: json['prospecto_nombre'] as String?,
      prospectoDni: json['prospecto_dni'] as String?,
      prospectoTelefono: json['prospecto_telefono'] as String?,
      latitud: json['latitud'] != null ? double.tryParse(json['latitud'].toString()) : null,
      longitud: json['longitud'] != null ? double.tryParse(json['longitud'].toString()) : null,
      distrito: json['distrito'] as String?,
      provincia: json['provincia'] as String?,
      departamento: json['departamento'] as String?,
      direccion: json['direccion'] as String?,
      referencia: json['referencia'] as String?,
      tipoCliente: json['tipo_cliente'] as String?,
      tipoVisita: json['tipo_visita'] as String? ?? 'prospeccion',
      negocioNombre: json['negocio_nombre'] as String?,
      negocioRubro: json['negocio_rubro'] as String?,
      ingresoDeclarado: double.tryParse(json['ingreso_declarado']?.toString() ?? '0') ?? 0,
      gastoDeclarado: double.tryParse(json['gasto_declarado']?.toString() ?? '0') ?? 0,
      patrimonio: double.tryParse(json['patrimonio']?.toString() ?? '0') ?? 0,
      activos: double.tryParse(json['activos']?.toString() ?? '0') ?? 0,
      pasivos: double.tryParse(json['pasivos']?.toString() ?? '0') ?? 0,
      fotoDniPath: json['foto_dni_path'] as String?,
      fotoNegocioPath: json['foto_negocio_path'] as String?,
      estadoFicha: json['estado_ficha'] as String? ?? 'borrador',
      scoreObtenido: double.tryParse(json['score_obtenido']?.toString() ?? '0') ?? 0,
      montoSolicitado: double.tryParse(json['monto_solicitado']?.toString() ?? '0') ?? 0,
      observaciones: json['observaciones'] as String?,
      creadaOffline: json['creada_offline'] == true,
      sincronizadaAt: json['sincronizada_at'] as String?,
      createdAt: json['created_at'] as String? ?? '',
      asesorNombre: json['asesor_nombre'] as String?,
      clienteNombre: json['cliente_nombre'] as String?,
      score: json['score'] != null ? double.tryParse(json['score'].toString()) : null,
      segmento: json['segmento'] as String?,
      recomendacion: json['recomendacion'] as String?,
      montoMaxSugerido: json['monto_max_sugerido'] != null
          ? double.tryParse(json['monto_max_sugerido'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cliente_user_id': clienteUserId,
      'prospecto_nombre': prospectoNombre,
      'prospecto_dni': prospectoDni,
      'prospecto_telefono': prospectoTelefono,
      'latitud': latitud,
      'longitud': longitud,
      'distrito': distrito,
      'provincia': provincia,
      'departamento': departamento,
      'direccion': direccion,
      'referencia': referencia,
      'tipo_cliente': tipoCliente,
      'tipo_visita': tipoVisita,
      'negocio_nombre': negocioNombre,
      'negocio_rubro': negocioRubro,
      'ingreso_declarado': ingresoDeclarado,
      'gasto_declarado': gastoDeclarado,
      'patrimonio': patrimonio,
      'activos': activos,
      'pasivos': pasivos,
      'monto_solicitado': montoSolicitado,
      'observaciones': observaciones,
      'creada_offline': creadaOffline,
    };
  }
}

class PerfilCliente {
  final String? userId;
  final String? nombres;
  final String? apellidos;
  final String? nombreCompleto;
  final String? dni;
  final String? tipoNegocio;
  final int? antiguedadNegocio;
  final bool? localPropio;
  final String? zonaNegocio;
  final double? ingresoMensualEst;
  final double? gastoMensualEst;
  final double? deudaActual;
  final int? entidadesDeuda;
  final String? estadoCliente;

  PerfilCliente({
    this.userId, this.nombres, this.apellidos, this.nombreCompleto, this.dni, this.tipoNegocio,
    this.antiguedadNegocio, this.localPropio, this.zonaNegocio,
    this.ingresoMensualEst, this.gastoMensualEst, this.deudaActual,
    this.entidadesDeuda, this.estadoCliente,
  });

  factory PerfilCliente.fromJson(Map<String, dynamic> json) {
    return PerfilCliente(
      userId: json['user_id'] as String?,
      nombreCompleto: json['nombre_completo'] as String?,
      nombres: json['nombres'] as String?,
      apellidos: json['apellidos'] as String?,
      dni: json['dni'] as String?,
      tipoNegocio: json['tipo_negocio'] as String?,
      antiguedadNegocio: json['antiguedad_negocio'] != null
          ? int.tryParse(json['antiguedad_negocio'].toString())
          : null,
      localPropio: json['local_propio'] == true,
      zonaNegocio: json['zona_negocio'] as String?,
      ingresoMensualEst: json['ingreso_mensual_est'] != null
          ? double.tryParse(json['ingreso_mensual_est'].toString())
          : null,
      gastoMensualEst: json['gasto_mensual_est'] != null
          ? double.tryParse(json['gasto_mensual_est'].toString())
          : null,
      deudaActual: json['deuda_actual'] != null
          ? double.tryParse(json['deuda_actual'].toString())
          : null,
      entidadesDeuda: json['entidades_deuda'] != null
          ? int.tryParse(json['entidades_deuda'].toString())
          : null,
      estadoCliente: json['estado_cliente'] as String?,
    );
  }
}
