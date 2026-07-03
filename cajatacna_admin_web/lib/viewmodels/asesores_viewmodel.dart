import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class AsesoresViewModel extends ChangeNotifier {
  final SupabaseService _api;

  AsesoresViewModel(this._api);

  bool _loading = false;
  bool _saving = false;
  String? _error;
  List<dynamic> _items = [];
  List<dynamic> _agencias = [];

  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  List<dynamic> get items => _items;
  List<dynamic> get agencias => _agencias;

  Future<void> loadAsesores() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.getAllAsesores();
      _items = result['items'] as List<dynamic>? ?? [];
    } catch (e) {
      _error = 'Error al cargar asesores: $e';
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> loadAgencias() async {
    try {
      final result = await _api.client.from('agencias').select('id, nombre').eq('activa', true);
      _agencias = result as List<dynamic>;
      notifyListeners();
    } catch (_) {}
  }

  Future<Map<String, dynamic>> crearAsesor({
    required String email,
    required String password,
    required String codigo,
    required String agenciaId,
    String rol = 'asesor',
    String especialidad = 'microempresa',
  }) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _api.crearAsesor(
        email: email,
        password: password,
        codigo: codigo,
        agenciaId: agenciaId,
        rol: rol,
        especialidad: especialidad,
      );
      if (result['exito'] == true) {
        await loadAsesores();
      }
      _saving = false;
      notifyListeners();
      return result;
    } catch (e) {
      _saving = false;
      _error = e.toString();
      notifyListeners();
      return {'exito': false, 'mensaje': e.toString()};
    }
  }

  Future<Map<String, dynamic>> actualizarAsesor(String userId, Map<String, dynamic> data) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _api.actualizarAsesor(userId, data);
      if (result['exito'] == true) await loadAsesores();
      _saving = false;
      notifyListeners();
      return result;
    } catch (e) {
      _saving = false;
      _error = e.toString();
      notifyListeners();
      return {'exito': false, 'mensaje': e.toString()};
    }
  }

  Future<Map<String, dynamic>> resetPassword(String userId, String password) async {
    _saving = true;
    notifyListeners();
    try {
      final result = await _api.resetPasswordAsesor(userId, password);
      _saving = false;
      notifyListeners();
      return result;
    } catch (e) {
      _saving = false;
      notifyListeners();
      return {'exito': false, 'mensaje': e.toString()};
    }
  }
}
