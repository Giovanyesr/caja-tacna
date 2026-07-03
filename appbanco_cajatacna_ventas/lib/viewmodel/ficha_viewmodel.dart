import 'package:flutter/foundation.dart';
import '../model/ficha_campo.dart';
import '../services/supabase_service.dart';

class FichaViewModel extends ChangeNotifier {
  final SupabaseService _api;

  List<FichaCampo> _fichas = [];
  List<FichaCampo> get fichas => _fichas;
  List<FichaCampo> get fichasPendientes =>
      _fichas.where((f) => f.estadoFicha == 'borrador').toList();
  List<FichaCampo> get fichasCompletadas =>
      _fichas.where((f) => f.estadoFicha == 'completada').toList();

  FichaCampo? _fichaActual;
  FichaCampo? get fichaActual => _fichaActual;

  Map<String, dynamic>? _evaluacion;
  Map<String, dynamic>? get evaluacion => _evaluacion;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  FichaViewModel(this._api);

  Future<void> loadFichas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getFichas();
      _fichas = data.map((j) => FichaCampo.fromJson(j)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadFicha(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _api.getFicha(id);
      _fichaActual = FichaCampo.fromJson(data);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> crearFicha(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _api.createFicha(data);
      await loadFichas();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarFicha(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _api.updateFicha(id, data);
      _fichaActual = FichaCampo.fromJson(result);
      await loadFichas();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> evaluarCredito(String fichaId, double monto, int plazo) async {
    _isLoading = true;
    _evaluacion = null;
    notifyListeners();
    try {
      final result = await _api.evaluarCredito(fichaId, monto, plazo);
      _evaluacion = result;
      await loadFicha(fichaId);
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
