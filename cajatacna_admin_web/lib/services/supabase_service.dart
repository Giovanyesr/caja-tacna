import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient client;

  SupabaseService(this.client);

  double _toDouble(dynamic v) => (v as num?)?.toDouble() ?? 0;

  Future<List<Map<String, dynamic>>> getColocacionesMensuales() async {
    final rows = await client
        .from('solicitudes_credito')
        .select('monto_solicitado, created_at')
        .eq('estado', 'desembolsado')
        .gte('created_at', DateTime(2025, 1, 1).toUtc().toIso8601String());
    final Map<String, double> porMes = {};
    for (final r in rows) {
      final d = r['created_at'] as String? ?? '';
      if (d.length >= 7) {
        final mes = d.substring(0, 7);
        porMes[mes] = (porMes[mes] ?? 0) + _toDouble(r['monto_solicitado']);
      }
    }
    final sorted = porMes.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return sorted.map((e) => {'mes': e.key, 'total': e.value}).toList();
  }

  Future<Map<String, dynamic>> getAdminDashboard() async {
    final desembolsados = await client
        .from('solicitudes_credito')
        .select('monto_solicitado')
        .eq('estado', 'desembolsado');
    final totalDesembolsado = desembolsados.fold<double>(0, (s, r) => s + _toDouble(r['monto_solicitado']));

    final ca = (await client.from('perfiles_clientes').select('id').eq('estado_cliente', 'activo')).length;

    final pendientes = await client
        .from('solicitudes_credito')
        .select('id')
        .filter('estado', 'in', '("enviado","recibido_comite","en_evaluacion")');

    final aa = (await client.from('asesores_negocio').select('id').eq('activo', true)).length;

    final now = DateTime.now();
    final colMes = await client
        .from('solicitudes_credito')
        .select('monto_solicitado')
        .eq('estado', 'desembolsado')
        .gte('updated_at', DateTime(now.year, now.month, 1).toUtc().toIso8601String());
    final colocacionesMes = colMes.fold<double>(0, (s, r) => s + _toDouble(r['monto_solicitado']));

    final montoPromedio = desembolsados.isEmpty ? 0.0 : totalDesembolsado / desembolsados.length;

    final cv = await client.from('cartera_vencida').select('saldo_vencido, monto_original');
    final totalSaldo = cv.fold<double>(0, (s, r) => s + _toDouble(r['saldo_vencido']));
    final totalOriginal = cv.fold<double>(0, (s, r) => s + _toDouble(r['monto_original']));
    final morosidad = (totalOriginal > 0) ? totalSaldo / totalOriginal * 100 : 0;

    final asesores = await client
        .from('asesores_negocio')
        .select('codigo_asesor, user_id')
        .eq('activo', true);
    final userIds = asesores.map((a) => a['user_id'] as String).toList();
    final sols = await client
        .from('solicitudes_credito')
        .select('asesor_id, monto_solicitado, estado');
    final asesoreSols = sols.where((s) => userIds.contains(s['asesor_id'] as String?)).toList();
    final productividad = asesores.map((a) {
      final uid = a['user_id'] as String? ?? '';
      final aeSols = asesoreSols.where((s) => s['asesor_id'] == uid).toList();
      final des = aeSols.where((s) => s['estado'] == 'desembolsado').length;
      final pend = aeSols.where((s) => s['estado'] == 'pendiente').length;
      final monto = aeSols.fold<double>(0, (s, r) => s + _toDouble(r['monto_solicitado']));
      return {
        'codigo': a['codigo_asesor'],
        'nombre': a['codigo_asesor'],
        'desembolsados': des,
        'pendientes': pend,
        'monto_total': monto,
      };
    }).toList();

    return {
      'total_desembolsado': totalDesembolsado,
      'clientes_activos': ca,
      'solicitudes_pendientes': pendientes.length,
      'asesores_activos': aa,
      'morosidad': morosidad,
      'colocaciones_mes': colocacionesMes,
      'monto_promedio': montoPromedio,
      'productividad': productividad,
    };
  }

  Future<Map<String, dynamic>> getAllSolicitudes({
    String? estado, String? busqueda, DateTime? fechaDesde, DateTime? fechaHasta,
    int limite = 100, int offset = 0,
  }) async {
    var query = client
        .from('solicitudes_credito')
        .select('*, asesores_negocio!asesor_id(codigo_asesor)');
    if (estado != null) query = query.eq('estado', estado);
    if (busqueda != null && busqueda.isNotEmpty) {
      query = query.or('numero_expediente.ilike.%$busqueda%,documento.ilike.%$busqueda%,nombres.ilike.%$busqueda%,apellidos.ilike.%$busqueda%');
    }
    if (fechaDesde != null) query = query.gte('created_at', fechaDesde.toUtc().toIso8601String());
    if (fechaHasta != null) query = query.lte('created_at', fechaHasta.toUtc().toIso8601String());
    final items = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limite - 1);

    var cq = client.from('solicitudes_credito').select('id');
    if (estado != null) cq = cq.eq('estado', estado);
    if (busqueda != null && busqueda.isNotEmpty) {
      cq = cq.or('numero_expediente.ilike.%$busqueda%,documento.ilike.%$busqueda%,nombres.ilike.%$busqueda%,apellidos.ilike.%$busqueda%');
    }
    if (fechaDesde != null) cq = cq.gte('created_at', fechaDesde.toUtc().toIso8601String());
    if (fechaHasta != null) cq = cq.lte('created_at', fechaHasta.toUtc().toIso8601String());
    final total = (await cq).length;

    return {
      'total': total,
      'items': items.map((r) => {
        'id': r['id'],
        'numero_expediente': r['numero_expediente'],
        'nombres': r['nombres'],
        'apellidos': r['apellidos'],
        'documento': r['documento'],
        'monto_solicitado': r['monto_solicitado'],
        'plazo_meses': r['plazo_meses'],
        'estado': r['estado'],
        'tasa_mensual': r['tasa_mensual'],
        'cuota_estimada': r['cuota_estimada'],
        'total_pagar': r['total_pagar'],
        'costo_financiero': r['costo_financiero'],
        'asesor_id': r['asesor_id'],
        'asesor_nombre': (r['asesores_negocio'] is Map) ? (r['asesores_negocio'] as Map)['codigo_asesor'] : null,
        'created_at': r['created_at'],
        'updated_at': r['updated_at'],
      }).toList(),
    };
  }

  Future<Map<String, dynamic>> getAllClientes({int limite = 100, int offset = 0, String? busqueda}) async {
    var query = client
        .from('perfiles_clientes')
        .select('*, cuentas_ahorro(saldo)');
    if (busqueda != null && busqueda.isNotEmpty) {
      query = query.or('dni.ilike.%$busqueda%,nombres.ilike.%$busqueda%,apellidos.ilike.%$busqueda%');
    }
    final items = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limite - 1);

    var cq = client.from('perfiles_clientes').select('id');
    if (busqueda != null && busqueda.isNotEmpty) {
      cq = cq.or('dni.ilike.%$busqueda%,nombres.ilike.%$busqueda%,apellidos.ilike.%$busqueda%');
    }
    final total = (await cq).length;

    final docs = items.map((r) => r['dni'] as String? ?? '').where((d) => d.isNotEmpty).toList();
    final sols = docs.isEmpty ? [] : await client
        .from('solicitudes_credito')
        .select('documento, estado')
        .inFilter('documento', docs);
    final creditosPorDoc = <String, int>{};
    for (final s in sols) {
      final doc = s['documento'] as String? ?? '';
      if (s['estado'] == 'desembolsado') {
        creditosPorDoc[doc] = (creditosPorDoc[doc] ?? 0) + 1;
      }
    }

    return {
      'total': total,
      'items': items.map((r) {
        final doc = r['dni'] as String? ?? '';
        return {
          'id': r['id'],
          'dni': doc,
          'nombres': r['nombres'],
          'apellidos': r['apellidos'],
          'estado_cliente': r['estado_cliente'],
          'puntaje_crediticio': r['puntaje_crediticio'],
          'ingreso_mensual_est': r['ingreso_mensual_est'],
          'deuda_actual': r['deuda_actual'],
          'tipo_negocio': r['tipo_negocio'],
          'zona_negocio': r['zona_negocio'],
          'saldo_cuenta': (r['cuentas_ahorro'] is Map) ? (r['cuentas_ahorro'] as Map)['saldo'] : null,
          'creditos_activos': creditosPorDoc[doc] ?? 0,
          'created_at': r['created_at'],
        };
      }).toList(),
    };
  }

  Future<Map<String, dynamic>> getAllAsesores() async {
    final items = await client
        .from('asesores_negocio')
        .select('*, agencias(nombre)');

    final sols = await client
        .from('solicitudes_credito')
        .select('asesor_id, estado');

    return {
      'items': items.map((r) {
        final uid = r['user_id'] as String? ?? '';
        final aeSols = sols.where((s) => s['asesor_id'] == uid).toList();
        final desembolsadosMes = aeSols.where((s) => s['estado'] == 'desembolsado').length;
        final pendientes = aeSols.where((s) => s['estado'] == 'pendiente').length;
        return {
          'id': r['id'],
          'user_id': uid,
          'codigo': r['codigo_asesor'],
          'nombres': r['codigo_asesor'],
          'agencia_id': r['agencia_id'],
          'agencia_nombre': (r['agencias'] is Map) ? (r['agencias'] as Map)['nombre'] : null,
          'especialidad': r['especialidad'],
          'rol': r['rol'],
          'activo': r['activo'],
          'meta_visitas_mes': r['meta_visitas_mes'],
          'meta_creditos_mes': r['meta_creditos_mes'],
          'meta_monto_mes': r['meta_monto_mes'],
          'visitas_mes_actual': r['visitas_mes_actual'],
          'creditos_mes_actual': r['creditos_mes_actual'],
          'monto_mes_actual': r['monto_mes_actual'],
          'desembolsados_mes': desembolsadosMes,
          'pendientes': pendientes,
        };
      }).toList(),
    };
  }

  Future<Map<String, dynamic>> getReporteMensual({int? anio, int? mes}) async {
    final params = <String, dynamic>{};
    if (anio != null) params['p_anio'] = anio;
    if (mes != null) params['p_mes'] = mes;
    final result = await client.rpc('get_reporte_mensual', params: params);
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> getReporteAgencias() async {
    final agencias = await client
        .from('agencias')
        .select('id, nombre, departamento')
        .eq('activa', true);

    final asesores = await client
        .from('asesores_negocio')
        .select('user_id, agencia_id')
        .eq('activo', true);

    final agenciaUsers = <String, List<String>>{};
    for (final a in asesores) {
      final aid = a['agencia_id'] as String? ?? '';
      final uid = a['user_id'] as String? ?? '';
      if (aid.isNotEmpty && uid.isNotEmpty) {
        agenciaUsers.putIfAbsent(aid, () => []).add(uid);
      }
    }

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1).toUtc().toIso8601String();

    final allSols = await client
        .from('solicitudes_credito')
        .select('asesor_id, monto_solicitado, created_at, estado');

    final items = <Map<String, dynamic>>[];
    for (final a in agencias) {
      final aid = a['id'] as String? ?? '';
      final userIds = agenciaUsers[aid] ?? [];
      final sols = allSols.where((s) => userIds.contains(s['asesor_id'] as String?)).toList();

      double totalDesembolsado = 0;
      int solicitudesMes = 0;
      for (final s in sols) {
        if (s['estado'] == 'desembolsado') {
          totalDesembolsado += _toDouble(s['monto_solicitado']);
        }
        final createdAt = s['created_at'] as String?;
        if (createdAt != null && createdAt.compareTo(startOfMonth) >= 0) {
          solicitudesMes++;
        }
      }

      items.add({
        'agencia_id': a['id'],
        'agencia_nombre': a['nombre'],
        'departamento': a['departamento'],
        'total_asesores': userIds.length,
        'total_desembolsado': totalDesembolsado,
        'solicitudes_mes': solicitudesMes,
      });
    }

    return {'items': items};
  }

  Future<Map<String, dynamic>> getSolicitudDetalle(String id) async {
    final result = await client
        .from('solicitudes_credito')
        .select('*, solicitudes_historial(*), solicitudes_documentos(*)')
        .eq('id', id)
        .single();
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> registrarDecisionComite(
      String solicitudId, String decision,
      {double? montoAprobado, String? observaciones}) async {
    final result = await client.rpc('registrar_decision_comite', params: {
      'p_solicitud_id': solicitudId,
      'p_decision': decision,
      'p_monto_aprobado': montoAprobado,
      'p_observaciones': observaciones,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> getClienteSolicitudes(String documento) async {
    final result = await client
        .from('solicitudes_credito')
        .select('id, numero_expediente, monto_solicitado, estado, created_at')
        .eq('documento', documento)
        .order('created_at', ascending: false);
    return result.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> getClienteHistorial(String documento) async {
    final result = await client
        .from('consultas_buro')
        .select('*')
        .eq('documento', documento)
        .order('created_at', ascending: false);
    return result.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> getCarteraVencida({int limite = 50, int offset = 0}) async {
    final items = await client
        .from('cartera_vencida')
        .select('*, perfiles_clientes!cliente_id(nombres, apellidos, dni, telefono)')
        .order('dias_mora', ascending: false)
        .range(offset, offset + limite - 1);

    final total = (await client.from('cartera_vencida').select('id')).length;

    return {
      'total': total,
      'items': items.map((e) => Map<String, dynamic>.from(e)).toList(),
    };
  }

  Future<Map<String, dynamic>?> getClienteByDni(String dni) async {
    final result = await client
        .from('perfiles_clientes')
        .select('*, cuentas_ahorro(*)')
        .eq('dni', dni)
        .maybeSingle();
    if (result == null) return null;
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> registrarDesembolso(
      String solicitudId, double monto, String fechaDesembolso, int diaPago) async {
    final result = await client.rpc('registrar_desembolso', params: {
      'p_solicitud_id': solicitudId,
      'p_monto_desembolsado': monto,
      'p_fecha_desembolso': fechaDesembolso,
      'p_dia_pago': diaPago,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<bool> checkAdminRole() async {
    final user = client.auth.currentUser;
    if (user == null) return false;
    final result = await client
        .from('asesores_negocio')
        .select('rol')
        .eq('user_id', user.id)
        .maybeSingle();
    return result != null && result['rol'] == 'administrador';
  }

  Future<Map<String, dynamic>> crearAsesor({
    required String email,
    required String password,
    required String codigo,
    required String agenciaId,
    String rol = 'asesor',
    String especialidad = 'microempresa',
  }) async {
    final result = await client.rpc('admin_crear_asesor', params: {
      'p_email': email,
      'p_password': password,
      'p_codigo': codigo,
      'p_agencia_id': agenciaId,
      'p_rol': rol,
      'p_especialidad': especialidad,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> actualizarAsesor(String userId, Map<String, dynamic> data) async {
    final result = await client.rpc('admin_actualizar_asesor', params: {
      'p_user_id': userId,
      'p_data': data,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> resetPasswordAsesor(String userId, String newPassword) async {
    final result = await client.rpc('admin_reset_password', params: {
      'p_user_id': userId,
      'p_password': newPassword,
    });
    return Map<String, dynamic>.from(result as Map);
  }
}
