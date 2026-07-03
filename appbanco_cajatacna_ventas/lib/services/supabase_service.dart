import 'dart:async';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class SupabaseService {
  final SupabaseClient _client;
  SupabaseClient get client => _client;

  SupabaseService(this._client);

  String? get _userId => _client.auth.currentUser?.id;

  Future<Map<String, dynamic>> login(String codigo, String password) async {
    final email = await _client.rpc('get_email_by_codigo', params: {'p_codigo': codigo});
    if (email == null) throw ApiException('Código de empleado no encontrado');
    final response = await _client.auth.signInWithPassword(email: email as String, password: password);
    final user = response.user;
    if (user == null) throw ApiException('Error al autenticar');
    final an = await _client.from('asesores_negocio').select('*, agencias!inner(nombre)').eq('user_id', user.id).single();
    return {
      'id': user.id,
      'nombre': user.userMetadata?['full_name'] as String? ?? '',
      'email': user.email ?? '',
      'rol': an['especialidad'] as String? ?? 'asesor',
      'codigo_asesor': an['codigo_asesor'] as String?,
      'especialidad': an['especialidad'] as String?,
      'zona_asignada': an['zona_asignada'] as String?,
      'agencia': an['agencias']?['nombre'] as String?,
    };
  }

  Future<List<Map<String, dynamic>>> getCartera() async {
    final rutas = await _client.from('rutas_planificadas')
        .select('*')
        .eq('asesor_id', _userId!)
        .eq('fecha_ruta', DateTime.now().toIso8601String().split('T')[0]);
    final seenSolicitudIds = <String>{};
    final results = <Map<String, dynamic>>[];
    for (final r in rutas) {
      final solicitudId = r['solicitud_id'] as String?;
      if (solicitudId != null) seenSolicitudIds.add(solicitudId);
      String nombre = 'Prospecto';
      String? tipoNegocio;
      String? zonaNegocio;
      if (r['cliente_user_id'] != null) {
        final pc = await _client.from('perfiles_clientes').select('nombres, apellidos, tipo_negocio, zona_negocio')
            .eq('user_id', r['cliente_user_id']).maybeSingle();
        if (pc != null) {
          nombre = '${pc['nombres']} ${pc['apellidos']}';
          tipoNegocio = pc['tipo_negocio'] as String?;
          zonaNegocio = pc['zona_negocio'] as String?;
        }
      } else if (r['prospecto_nombre'] != null) {
        nombre = r['prospecto_nombre'] as String;
      }
      results.add({
        'id': r['id'] as String?,
        'solicitud_id': solicitudId,
        'cliente_user_id': r['cliente_user_id'] as String?,
        'cliente_nombre': nombre,
        'tipo_visita': r['tipo_visita'] as String? ?? 'prospeccion',
        'estado_ruta': r['estado'] as String? ?? 'pendiente',
        'tipo_negocio': tipoNegocio,
        'zona_negocio': zonaNegocio,
        'latitud_cliente': r['latitud_cliente'] != null
            ? double.tryParse(r['latitud_cliente'].toString())
            : null,
        'longitud_cliente': r['longitud_cliente'] != null
            ? double.tryParse(r['longitud_cliente'].toString())
            : null,
        'distrito': r['distrito'] as String? ?? r['referencia_dir'] as String?,
        'referencia_dir': r['referencia_dir'] as String?,
        'monto_estimado': r['monto_estimado'],
        'hora_sugerida': r['hora_sugerida'] as String?,
      });
    }

    try {
      final solicitudes = await _client.from('solicitudes_credito')
          .select('id, nombres, apellidos, documento, monto_solicitado, estado, tipo_negocio, destino_credito')
          .eq('asesor_id', _userId!)
          .inFilter('estado', ['enviado', 'recibido_comite', 'en_comite', 'en_evaluacion']);

      for (final s in solicitudes) {
        final sid = s['id'] as String;
        if (seenSolicitudIds.contains(sid)) continue;
        final dni = s['documento'] as String?;
        String? clienteUserId;
        String? zonaNegocio;
        if (dni != null) {
          final pc = await _client.from('perfiles_clientes')
              .select('user_id, zona_negocio')
              .eq('dni', dni)
              .maybeSingle();
          if (pc != null) {
            clienteUserId = pc['user_id'] as String?;
            zonaNegocio = pc['zona_negocio'] as String?;
          }
        }
        
        final estado = s['estado'] as String? ?? '';
        final estadoRuta = (estado == 'en_comite' || estado == 'en_evaluacion') ? 'visitado' : 'pendiente';

        results.add({
          'id': sid,
          'solicitud_id': sid,
          'cliente_user_id': clienteUserId,
          'cliente_nombre': '${s['nombres']} ${s['apellidos']}',
          'tipo_visita': 'nueva_solicitud',
          'estado_ruta': estadoRuta,
          'tipo_negocio': s['tipo_negocio'] as String?,
          'zona_negocio': zonaNegocio,
          'latitud_cliente': null,
          'longitud_cliente': null,
          'distrito': null,
          'referencia_dir': null,
          'monto_estimado': s['monto_solicitado'] != null ? double.tryParse(s['monto_solicitado'].toString()) : null,
          'hora_sugerida': '09:00 AM',
        });
      }
    } catch (_) {}

    return results;
  }

  Future<Map<String, dynamic>> getResumen() async {
    final list = await getCartera();
    final total = list.length;
    final visitados = list.where((r) => r['estado_ruta'] == 'visitado').length;
    return {
      'total_visitas': total,
      'visitas_realizadas': visitados,
      'pendientes': total - visitados,
    };
  }

  Future<List<Map<String, dynamic>>> getFichas() async {
    final fichas = await _client.from('fichas_campo').select('*, perfiles_clientes!left(nombres, apellidos), scores_transaccionales!left(score, segmento, recomendacion, monto_max_sugerido)')
        .eq('asesor_id', _userId!).order('created_at', ascending: false);
    return fichas.map((f) {
      String? clienteNombre;
      if (f['perfiles_clientes'] != null) {
        final pc = f['perfiles_clientes'] as Map<String, dynamic>?;
        if (pc != null) clienteNombre = '${pc['nombres']} ${pc['apellidos']}';
      }
      final st = f['scores_transaccionales'] as Map<String, dynamic>?;
      return {
        ...f,
        'cliente_nombre': clienteNombre ?? f['prospecto_nombre'],
        'score': st?['score'],
        'segmento': st?['segmento'],
        'recomendacion': st?['recomendacion'],
        'monto_max_sugerido': st?['monto_max_sugerido'],
      };
    }).toList();
  }

  Future<Map<String, dynamic>> getFicha(String id) async {
    final ficha = await _client.from('fichas_campo').select('*, perfiles_clientes!left(nombres, apellidos), scores_transaccionales!left(score, segmento, recomendacion, monto_max_sugerido)')
        .eq('id', id).single();
    final st = ficha['scores_transaccionales'] as Map<String, dynamic>?;
    String? clienteNombre;
    if (ficha['perfiles_clientes'] != null) {
      final pc = ficha['perfiles_clientes'] as Map<String, dynamic>?;
      if (pc != null) clienteNombre = '${pc['nombres']} ${pc['apellidos']}';
    }
    return {
      ...ficha,
      'cliente_nombre': clienteNombre ?? ficha['prospecto_nombre'],
      'asesor_nombre': null,
      'score': st?['score'],
      'segmento': st?['segmento'],
      'recomendacion': st?['recomendacion'],
      'monto_max_sugerido': st?['monto_max_sugerido'],
    };
  }

  Future<Map<String, dynamic>> createFicha(Map<String, dynamic> data) async {
    final result = await _client.from('fichas_campo').insert({
      'asesor_id': _userId,
      ...data,
    }).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> updateFicha(String id, Map<String, dynamic> data) async {
    final result = await _client.from('fichas_campo').update(data).eq('id', id).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> evaluarCredito(String fichaId, double monto, int plazo) async {
    final result = await _client.rpc('evaluar_credito_campo', params: {
      'p_ficha_id': fichaId,
      'p_monto': monto,
      'p_plazo_meses': plazo,
    });
    return result as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getAlertas() async {
    final alertas = await _client.from('alertas_cartera')
        .select('*')
        .eq('asesor_id', _userId!)
        .eq('leida', false)
        .order('created_at', ascending: false);
    return alertas.map((a) => Map<String, dynamic>.from(a)).toList();
  }

  Future<void> marcarAlertaLeida(String alertaId) async {
    await _client.from('alertas_cartera').update({'leida': true}).eq('id', alertaId);
  }

  Future<List<Map<String, dynamic>>> getCampanas() async {
    final campanas = await _client.from('campanas_activas')
        .select('*, perfiles_clientes!left(nombres, apellidos)')
        .eq('asesor_id', _userId!)
        .eq('activa', true)
        .order('fecha_vencimiento');
    return campanas.map((c) {
      String? clienteNombre;
      if (c['perfiles_clientes'] != null) {
        final pc = c['perfiles_clientes'] as Map<String, dynamic>?;
        if (pc != null) clienteNombre = '${pc['nombres']} ${pc['apellidos']}';
      }
      return {
        ...c,
        'cliente_nombre': clienteNombre,
      };
    }).toList();
  }

  Future<void> gestionarCampana(String campanaId) async {
    await _client.from('campanas_activas').update({'gestionada': true}).eq('id', campanaId);
  }

  Future<Map<String, dynamic>> crearDesertor(Map<String, dynamic> data) async {
    final result = await _client.from('clientes_desertores').insert({
      'asesor_id': _userId,
      ...data,
    }).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final embudo = await _client.from('vw_embudo_colocacion').select('*');
    final asesores = await _client.from('vw_dashboard_asesor').select('*');
    final alertasCount = (await _client.from('alertas_cartera')
        .select('id')
        .eq('asesor_id', _userId!)
        .eq('leida', false)).length;
    return {
      'embudo': embudo,
      'asesor': asesores.isNotEmpty ? asesores.first : {},
      'alertas_no_leidas': alertasCount,
      'usuarios': {'total_usuarios': 0, 'total_clientes': 0, 'total_asesores': 0},
      'scoring': {'score_promedio': 0, 'clientes_premium': 0, 'clientes_riesgo': 0},
      'tendencia': [],
    };
  }

  Future<Map<String, dynamic>> getClientes({int page = 0, int pageSize = 50}) async {
    final clientes = await _client.from('perfiles_clientes').select('*').order('apellidos').range(page * pageSize, (page + 1) * pageSize - 1);
    return {'clientes': clientes};
  }

  Future<Map<String, dynamic>> getCliente(String id) async {
    final cliente = await _client.from('perfiles_clientes').select('*').eq('user_id', id).single();
    final result = Map<String, dynamic>.from(cliente);
    try {
      final score = await _client.from('scores_transaccionales').select('score, segmento, recomendacion, monto_max_sugerido').eq('user_id', id).maybeSingle();
      if (score != null) result.addAll(Map<String, dynamic>.from(score));
    } catch (_) {}
    return result;
  }

  Future<List<Map<String, dynamic>>> getMovimientos(String userId) async {
    final mov = await _client.from('movimientos_mensuales')
        .select('*')
        .eq('user_id', userId)
        .order('periodo', ascending: false)
        .limit(12);
    return mov.map((m) => Map<String, dynamic>.from(m)).toList();
  }

  Future<List<Map<String, dynamic>>> getSolicitudes() async {
    final now = DateTime.now();
    final inicioMes = DateTime(now.year, now.month, 1).toIso8601String();
    final solicitudes = await _client.from('solicitudes_credito')
        .select('*')
        .eq('asesor_id', _userId!)
        .gte('created_at', inicioMes)
        .order('created_at', ascending: false);
    return solicitudes.map((s) => Map<String, dynamic>.from(s)).toList();
  }

  Future<Map<String, dynamic>> createSolicitud(Map<String, dynamic> data) async {
    final result = await _client.from('solicitudes_credito').insert({
      'asesor_id': _userId,
      ...data,
    }).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> updateSolicitud(String id, Map<String, dynamic> data) async {
    final result = await _client.from('solicitudes_credito')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return Map<String, dynamic>.from(result);
  }

  Future<List<Map<String, dynamic>>> getDocumentos(String solicitudId) async {
    final docs = await _client.from('solicitudes_documentos')
        .select('*')
        .eq('solicitud_id', solicitudId)
        .order('created_at');
    return docs.map((d) => Map<String, dynamic>.from(d)).toList();
  }

  Future<Map<String, dynamic>> crearDocumento(Map<String, dynamic> data) async {
    final result = await _client.from('solicitudes_documentos').insert(data).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<void> uploadDocumento(String path, File archivo) async {
    await _client.storage.from('documentos-solicitudes').upload(path, archivo, fileOptions: const FileOptions(upsert: true));
  }

  Future<void> eliminarDocumentoStorage(String path) async {
    try {
      await _client.storage.from('documentos-solicitudes').remove([path]);
    } catch (_) {}
  }

  Future<void> eliminarDocumentoDb(String docId) async {
    await _client.from('solicitudes_documentos').delete().eq('id', docId);
  }

  Future<String?> getDocumentoUrl(String path) async {
    try {
      final url = _client.storage.from('documentos-solicitudes').getPublicUrl(path);
      return url;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getConsultasBuro(String documento) async {
    final consultas = await _client.from('consultas_buro')
        .select('*')
        .eq('asesor_id', _userId!)
        .eq('documento', documento)
        .order('created_at', ascending: false)
        .limit(1);
    return consultas.map((c) => Map<String, dynamic>.from(c)).toList();
  }

  Future<Map<String, dynamic>> crearConsultaBuro(Map<String, dynamic> data) async {
    final result = await _client.from('consultas_buro').insert({
      'asesor_id': _userId,
      ...data,
    }).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<List<Map<String, dynamic>>> getHistorial(String solicitudId) async {
    final rows = await _client.from('solicitudes_historial')
        .select('*')
        .eq('solicitud_id', solicitudId)
        .order('created_at', ascending: false);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<List<Map<String, dynamic>>> getNotas(String solicitudId) async {
    final rows = await _client.from('solicitudes_notas_internas')
        .select('*')
        .eq('solicitud_id', solicitudId)
        .order('created_at', ascending: false);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<Map<String, dynamic>> crearNota(String solicitudId, String contenido) async {
    final result = await _client.from('solicitudes_notas_internas').insert({
      'solicitud_id': solicitudId,
      'asesor_id': _userId,
      'contenido': contenido,
    }).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<void> eliminarNota(String notaId) async {
    await _client.from('solicitudes_notas_internas').delete().eq('id', notaId);
  }

  Future<List<Map<String, dynamic>>> getNotificaciones() async {
    final rows = await _client.from('solicitudes_notificaciones')
        .select('*')
        .eq('asesor_id', _userId!)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<void> marcarNotificacionLeida(String notifId) async {
    await _client.from('solicitudes_notificaciones').update({'leida': true}).eq('id', notifId);
  }

  RealtimeChannel suscribirSolicitud(String solicitudId, void Function(Map<String, dynamic> payload) onCambio) {
    return _client
        .channel('solicitud-$solicitudId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          table: 'solicitudes_credito',
          schema: 'public',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'id', value: solicitudId),
          callback: (payload) {
            onCambio(Map<String, dynamic>.from(payload.newRecord));
          },
        )
        .subscribe();
  }

  Future<List<Map<String, dynamic>>> getCarteraVencida() async {
    final rows = await _client.from('cartera_vencida')
        .select('*')
        .eq('asesor_id', _userId!)
        .order('dias_mora', ascending: false);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<Map<String, dynamic>> crearGestion(Map<String, dynamic> data) async {
    final result = await _client.from('gestiones_cobranza').insert({
      'asesor_id': _userId,
      ...data,
    }).select().single();
    return Map<String, dynamic>.from(result);
  }

  Future<List<Map<String, dynamic>>> getGestiones(String carteraId) async {
    final rows = await _client.from('gestiones_cobranza')
        .select('*')
        .eq('cartera_id', carteraId)
        .order('created_at', ascending: false);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<void> actualizarSaldoVencido(String carteraId, double nuevoSaldo) async {
    await _client.from('cartera_vencida').update({'saldo_vencido': nuevoSaldo}).eq('id', carteraId);
  }

  Future<Map<String, dynamic>> recepcionarSolicitud(String solicitudId, {String? observaciones}) async {
    final result = await _client.rpc('recepcionar_solicitud', params: {
      'p_solicitud_id': solicitudId,
      'p_observaciones': observaciones,
    });
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> registrarVisitaCampo(
    String solicitudId,
    String resultado, {
    String? observaciones,
    double? latitud,
    double? longitud,
  }) async {
    final result = await _client.rpc('registrar_visita_campo', params: {
      'p_solicitud_id': solicitudId,
      'p_resultado': resultado,
      'p_observaciones': observaciones,
      'p_latitud': latitud,
      'p_longitud': longitud,
    });
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> promoverAComite(String solicitudId) async {
    final result = await _client.rpc('promover_a_comite', params: {
      'p_solicitud_id': solicitudId,
    });
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> registrarDecisionComite(
      String solicitudId, String decision,
      {double? montoAprobado, String? observaciones}) async {
    final result = await _client.rpc('registrar_decision_comite', params: {
      'p_solicitud_id': solicitudId,
      'p_decision': decision,
      'p_monto_aprobado': montoAprobado,
      'p_observaciones': observaciones,
    });
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> registrarDesembolso(
      String solicitudId, double monto, String fechaDesembolso, int diaPago) async {
    final result = await _client.rpc('registrar_desembolso', params: {
      'p_solicitud_id': solicitudId,
      'p_monto_desembolsado': monto,
      'p_fecha_desembolso': fechaDesembolso,
      'p_dia_pago': diaPago,
    });
    return result as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }
}
