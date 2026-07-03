import 'package:flutter/foundation.dart';
import '../model/solicitud_credito.dart';
import '../services/supabase_service.dart';

class SolicitudViewModel extends ChangeNotifier {
  final SupabaseService _api;

  SolicitudViewModel(this._api);

  List<SolicitudCredito> _solicitudes = [];
  List<SolicitudCredito> get solicitudes => _solicitudes;

  SolicitudCredito? _borradorActual;
  SolicitudCredito? get borradorActual => _borradorActual;

  Map<String, dynamic> _simulacion = {};
  Map<String, dynamic> get simulacion => _simulacion;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int get totalEnviadas => _solicitudes.where((s) => s.estado != 'borrador').length;
  int get totalAprobadas => _solicitudes.where((s) => s.estado == 'aprobado').length;
  int get totalDesembolsadas => _solicitudes.where((s) => s.estado == 'desembolsado').length;
  double get montoTotalAprobado {
    final aprobadas = _solicitudes.where((s) => s.estado == 'aprobado' || s.estado == 'desembolsado');
    return aprobadas.fold(0.0, (sum, s) => sum + s.montoSolicitado);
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

  Map<String, dynamic> simularCredito(double monto, int plazo) {
    final tem = SimuladorCredito.calcularTasaMensual();
    final cuota = SimuladorCredito.calcularCuota(monto, plazo, tasaMensual: tem);
    final total = cuota * plazo;
    final costo = total - monto;
    _simulacion = {
      'cuota': cuota,
      'total_pagar': total,
      'costo_financiero': costo,
      'tea': 40.92,
      'tem': tem * 100,
      'monto': monto,
      'plazo': plazo,
    };
    notifyListeners();
    return _simulacion;
  }

  Future<String?> guardarSolicitud(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _api.createSolicitud(data);
      await loadSolicitudes();
      return result['id'] as String;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarSolicitud(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _api.updateSolicitud(id, data);
      await loadSolicitudes();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> enviarSolicitud(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      final numExp = 'EXP-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
      await _api.updateSolicitud(id, {
        'estado': 'enviado',
        'numero_expediente': numExp,
        'pendiente_sync': false,
        'paso_alcanzado': 4,
      });
      await loadSolicitudes();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void limpiarBorrador() {
    _borradorActual = null;
    notifyListeners();
  }
}
