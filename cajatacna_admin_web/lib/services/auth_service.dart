import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends ChangeNotifier {
  final SupabaseClient _client;
  User? _user;
  bool _isAdmin = false;
  bool _loading = false;
  String? _error;

  AuthService(this._client);

  User? get user => _user;
  bool get isAdmin => _isAdmin;
  bool get isLoggedIn => _user != null && _isAdmin;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _client.auth.signInWithPassword(email: email, password: password);
      _user = result.user;

      if (_user != null) {
        final check = await _client
            .from('asesores_negocio')
            .select('rol')
            .eq('user_id', _user!.id)
            .maybeSingle();
        _isAdmin = check != null && (check['rol'] == 'administrador' || check['rol'] == 'supervisor');

        if (!_isAdmin) {
          await _client.auth.signOut();
          _user = null;
          _error = 'No tienes permisos de administrador';
        }
      }

      _loading = false;
      notifyListeners();
      return _isAdmin;
    } catch (e) {
      _error = e.toString();
      _user = null;
      _isAdmin = false;
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _client.auth.signOut();
    _user = null;
    _isAdmin = false;
    _error = null;
    notifyListeners();
  }

  Future<bool> tryRestoreSession() async {
    final session = _client.auth.currentSession;
    if (session != null) {
      _user = session.user;
      if (_user != null) {
        final check = await _client
            .from('asesores_negocio')
            .select('rol')
            .eq('user_id', _user!.id)
            .maybeSingle();
        _isAdmin = check != null && (check['rol'] == 'administrador' || check['rol'] == 'supervisor');
        if (!_isAdmin) {
          await _client.auth.signOut();
          _user = null;
        }
      }
      notifyListeners();
      return _isAdmin;
    }
    return false;
  }
}
