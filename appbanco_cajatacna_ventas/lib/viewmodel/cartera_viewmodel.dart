import 'package:flutter/foundation.dart';
import '../model/cliente_visita.dart';
import '../services/supabase_service.dart';

class CarteraViewModel extends ChangeNotifier {
  final SupabaseService _api;

  List<ClienteVisita> _clientes = [];
  List<ClienteVisita> get clientes => _clientes;

  int totalVisitas = 0;
  int visitasRealizadas = 0;
  int pendientes = 0;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  CarteraViewModel(this._api);

  Future<void> loadCartera() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _api.getCartera();
      _clientes = data.map((j) => ClienteVisita.fromJson(j)).toList();

      final resumen = await _api.getResumen();
      totalVisitas = int.tryParse(resumen['total_visitas']?.toString() ?? '0') ?? 0;
      visitasRealizadas = int.tryParse(resumen['visitas_realizadas']?.toString() ?? '0') ?? 0;
      pendientes = int.tryParse(resumen['pendientes']?.toString() ?? '0') ?? 0;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar datos: ${e.toString()}';
      notifyListeners();
    }
  }

  void reset() {
    _clientes = [];
    totalVisitas = 0;
    visitasRealizadas = 0;
    pendientes = 0;
    notifyListeners();
  }
}
