import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

enum AuthState { loading, success, error, idle }

class AuthViewModel extends ChangeNotifier {
  final SupabaseService _api;

  AuthState _state = AuthState.idle;
  AuthState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _dni;
  String? get dni => _dni;

  SupabaseService get api => _api;

  AuthViewModel(this._api);

  bool get sesionActiva => _api.client.auth.currentSession != null;

  Future<bool> login(String identificador, String password) async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      await _api.login(identificador, password);
      _dni = await _fetchDni();
      _state = AuthState.success;
      _errorMessage = null;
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

  Future<String?> _fetchDni() async {
    try {
      final perfil = await _api.client
          .from('perfiles_clientes')
          .select('dni')
          .eq('user_id', _api.client.auth.currentUser!.id)
          .maybeSingle();
      return perfil?['dni'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> resetState() async {
    await _api.logout();
    _state = AuthState.idle;
    _errorMessage = null;
    _dni = null;
    notifyListeners();
  }
}
