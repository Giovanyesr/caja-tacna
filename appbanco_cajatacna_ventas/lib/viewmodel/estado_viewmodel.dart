import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/solicitud_credito.dart';
import '../model/solicitud_evento.dart';
import '../services/supabase_service.dart';

class EstadoViewModel extends ChangeNotifier {
  final SupabaseService _api;
  RealtimeChannel? _channel;

  EstadoViewModel(this._api);

  List<SolicitudCredito> _solicitudes = [];
  List<SolicitudCredito> get solicitudes => _solicitudes;

  List<SolicitudEvento> _historial = [];
  List<SolicitudEvento> get historial => _historial;

  List<NotaInterna> _notas = [];
  List<NotaInterna> get notas => _notas;

  List<Map<String, dynamic>> _notificaciones = [];
  List<Map<String, dynamic>> get notificaciones => _notificaciones;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int _selectedTab = 0;
  int get selectedTab => _selectedTab;

  void setTab(int index) {
    _selectedTab = index;
    notifyListeners();
  }

  int get totalBorrador => _solicitudes.where((s) => s.estado == 'borrador').length;
  int get totalEnviadas => _solicitudes.where((s) => s.estado == 'enviado' || s.estado == 'recibido_comite' || s.estado == 'en_comite' || s.estado == 'en_evaluacion').length;
  int get totalAprobadas => _solicitudes.where((s) => s.estado == 'aprobado' || s.estado == 'condicionado').length;
  int get totalDesembolsadas => _solicitudes.where((s) => s.estado == 'desembolsado').length;
  int get totalRechazadas => _solicitudes.where((s) => s.estado == 'rechazado').length;

  List<SolicitudCredito> get solicitudesFiltradas {
    switch (_selectedTab) {
      case 0: return _solicitudes;
      case 1: return _solicitudes.where((s) => s.estado == 'enviado' || s.estado == 'recibido_comite' || s.estado == 'en_comite' || s.estado == 'en_evaluacion').toList();
      case 2: return _solicitudes.where((s) => s.estado == 'aprobado' || s.estado == 'condicionado').toList();
      case 3: return _solicitudes.where((s) => s.estado == 'desembolsado').toList();
      case 4: return _solicitudes.where((s) => s.estado == 'rechazado').toList();
      default: return [];
    }
  }

  Future<void> loadSolicitudes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getSolicitudes();
      _solicitudes = data.map((j) => SolicitudCredito.fromJson(j)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadHistorial(String solicitudId) async {
    try {
      final data = await _api.getHistorial(solicitudId);
      _historial = data.map((j) => SolicitudEvento.fromJson(j)).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadNotas(String solicitudId) async {
    try {
      final data = await _api.getNotas(solicitudId);
      _notas = data.map((j) => NotaInterna.fromJson(j)).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> agregarNota(String solicitudId, String contenido) async {
    try {
      await _api.crearNota(solicitudId, contenido);
      await loadNotas(solicitudId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> eliminarNota(String notaId) async {
    try {
      await _api.eliminarNota(notaId);
      _notas.removeWhere((n) => n.id == notaId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadNotificaciones() async {
    try {
      _notificaciones = await _api.getNotificaciones();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> marcarNotificacionLeida(String notifId) async {
    try {
      await _api.marcarNotificacionLeida(notifId);
      final idx = _notificaciones.indexWhere((n) => n['id'] == notifId);
      if (idx != -1) _notificaciones[idx]['leida'] = true;
      notifyListeners();
    } catch (_) {}
  }

  int get notificacionesNoLeidas => _notificaciones.where((n) => n['leida'] != true).length;

  void suscribirseRealtime() {
    _channel?.unsubscribe();
    _channel = _api.client
        .channel('estado-solicitudes')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          table: 'solicitudes_credito',
          schema: 'public',
          callback: (_) => loadSolicitudes(),
        )
        .subscribe();
  }

  void cancelarSuscripcion() {
    _channel?.unsubscribe();
    _channel = null;
  }

  Future<bool> actualizarEstado(String id, String nuevoEstado) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _api.updateSolicitud(id, {'estado': nuevoEstado});
      await loadSolicitudes();
      await loadHistorial(id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    cancelarSuscripcion();
    super.dispose();
  }
}
