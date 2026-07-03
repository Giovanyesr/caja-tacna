import 'package:flutter/foundation.dart';
import '../model/asesor.dart';
import '../services/supabase_service.dart';

enum AuthState { loading, success, error, idle }

class AuthOficialViewModel extends ChangeNotifier {
  final SupabaseService _api;

  AuthState _state = AuthState.idle;
  AuthState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Asesor? _asesor;
  Asesor? get asesor => _asesor;

  AuthOficialViewModel(this._api);

  bool get sesionActiva => _api.client.auth.currentSession != null;

  Future<bool> verificarSesionExistente() async {
    final session = _api.client.auth.currentSession;
    if (session == null) return false;
    _state = AuthState.success;
    notifyListeners();
    return true;
  }

  Future<bool> login(String employeeCode, String pass) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final usuarioData = await _api.login(employeeCode, pass);
      _asesor = Asesor.fromJson(usuarioData);
      _state = AuthState.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _state = AuthState.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'Error de conexión: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> resetState() async {
    await _api.logout();
    _state = AuthState.idle;
    _errorMessage = null;
    _asesor = null;
    notifyListeners();
  }
}
