import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class DashboardViewModel extends ChangeNotifier {
  final SupabaseService _api;

  DashboardViewModel(this._api);

  bool _loading = false;
  String? _error;
  Map<String, dynamic> _data = {};
  List<Map<String, dynamic>> _colocacionesMensuales = [];

  bool get loading => _loading;
  String? get error => _error;
  Map<String, dynamic> get data => _data;

  String get totalDesembolsado => _formatMoney(_data['total_desembolsado']);
  String get clientesActivos => '${_data['clientes_activos'] ?? 0}';
  String get solicitudesPendientes => '${_data['solicitudes_pendientes'] ?? 0}';
  String get asesoresActivos => '${_data['asesores_activos'] ?? 0}';
  String get morosidad => '${(_data['morosidad'] as num?)?.toStringAsFixed(1) ?? '0'}%';
  String get colocacionesMes => _formatMoney(_data['colocaciones_mes']);
  String get montoPromedio => _formatMoney(_data['monto_promedio']);
  List<dynamic> get productividad => _data['productividad'] as List<dynamic>? ?? [];
  List<Map<String, dynamic>> get colocacionesMensuales => _colocacionesMensuales;

  String _formatMoney(dynamic value) {
    final num v = (value as num?)?.toDouble() ?? 0;
    return 'S/ ${v.toStringAsFixed(2)}';
  }

  Future<void> loadDashboard() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _api.getAdminDashboard();
      _colocacionesMensuales = await _api.getColocacionesMensuales();
    } catch (e) {
      _error = 'Error al cargar dashboard: $e';
    }

    _loading = false;
    notifyListeners();
  }
}
