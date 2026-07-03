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

  Future<Map<String, dynamic>> login(String identificador, String password) async {
    final email = await _client.rpc('get_email_by_identificador', params: {'p_identificador': identificador});
    if (email == null) throw ApiException('Credenciales inválidas');
    final response = await _client.auth.signInWithPassword(email: email as String, password: password);
    final user = response.user;
    if (user == null) throw ApiException('Error al autenticar');
    return {
      'token': response.session?.accessToken ?? '',
      'cliente': {
        'id': user.id,
        'dni': user.userMetadata?['dni'] as String? ?? '',
        'nombre': user.userMetadata?['full_name'] as String? ?? user.email ?? '',
      },
    };
  }

  Future<Map<String, dynamic>> getDashboard() async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final result = await _client.rpc('get_dashboard_cliente', params: {'p_user_id': _userId});
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getPerfil() async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final perfil = await _client
        .from('perfiles_clientes')
        .select('nombres, apellidos, dni, tipo_negocio, antiguedad_negocio, zona_negocio, estado_cliente')
        .eq('user_id', _userId!)
        .maybeSingle();
    if (perfil == null) throw ApiException('Perfil no encontrado');
    final result = Map<String, dynamic>.from(perfil);
    result['email'] = _client.auth.currentUser?.email ?? '';
    return result;
  }

  Future<List<Map<String, dynamic>>> getSolicitudes(String dniCliente) async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final solicitudes = await _client
        .from('solicitudes_credito')
        .select('id, created_at, monto_solicitado, plazo_meses, estado, nombres, apellidos, numero_expediente')
        .eq('documento', dniCliente)
        .order('created_at', ascending: false);
    return solicitudes.map((s) => Map<String, dynamic>.from(s)).toList();
  }

  RealtimeChannel? _solicitudesSub;

  RealtimeChannel listenSolicitudes(String dniCliente, void Function(Map<String, dynamic> payload) onUpdate) {
    _solicitudesSub?.unsubscribe();
    _solicitudesSub = _client
        .channel('solicitudes_realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'solicitudes_credito',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'documento', value: dniCliente),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
    return _solicitudesSub!;
  }

  void unsubscribeSolicitudes() {
    _solicitudesSub?.unsubscribe();
    _solicitudesSub = null;
  }

  Future<List<Map<String, dynamic>>> getServiciosDisponibles() async {
    final result = await _client.rpc('get_servicios_disponibles');
    return (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> pagarServicio(
      String servicioId, String codigoSuministro, double monto, String cuentaOrigenId) async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final result = await _client.rpc('pagar_servicio', params: {
      'p_user_id': _userId,
      'p_servicio_id': servicioId,
      'p_codigo_suministro': codigoSuministro,
      'p_monto': monto,
      'p_cuenta_origen_id': cuentaOrigenId,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> getHistorialPagos() async {
    if (_userId == null) return [];
    final result = await _client.rpc('get_historial_pagos', params: {'p_user_id': _userId});
    return (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> realizarTransferencia(
      String cuentaOrigenId, String cuentaDestinoNumero, double monto,
      {String tipo = 'propia', String? descripcion}) async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final result = await _client.rpc('realizar_transferencia', params: {
      'p_user_id': _userId,
      'p_cuenta_origen_id': cuentaOrigenId,
      'p_cuenta_destino_numero': cuentaDestinoNumero,
      'p_monto': monto,
      'p_tipo': tipo,
      'p_descripcion': descripcion,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> getHistorialTransferencias() async {
    if (_userId == null) return [];
    final result = await _client.rpc('get_historial_transferencias', params: {'p_user_id': _userId});
    return (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getTiposCambio() async {
    final result = await _client.rpc('get_tipos_cambio');
    return (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> solicitarAdelantoSueldo(double monto, String cuentaDestinoId) async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final result = await _client.rpc('solicitar_adelanto_sueldo', params: {
      'p_user_id': _userId,
      'p_monto': monto,
      'p_cuenta_destino_id': cuentaDestinoId,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> pagarTarjetaCredito(
      String tarjetaId, String cuentaOrigenId, double monto) async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final result = await _client.rpc('pagar_tarjeta_credito', params: {
      'p_user_id': _userId,
      'p_tarjeta_id': tarjetaId,
      'p_cuenta_origen_id': cuentaOrigenId,
      'p_monto': monto,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> getAgencias() async {
    final result = await _client.rpc('get_agencias');
    return (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> crearSolicitud({
    required double monto,
    required int plazo,
    required String destino,
    String garantia = 'sin_garantia',
    String producto = 'Credito Empresarial - Microempresa',
    double tea = 43.92,
  }) async {
    if (_userId == null) throw ApiException('No hay sesión activa');
    final result = await _client.rpc('crear_solicitud_cliente', params: {
      'p_user_id': _userId,
      'p_monto': monto,
      'p_plazo_meses': plazo,
      'p_destino': destino,
      'p_garantia': garantia,
      'p_producto': producto,
      'p_tea': tea,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<void> logout() async {
    unsubscribeSolicitudes();
    await _client.auth.signOut();
  }
}
