import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class ClientesViewModel extends ChangeNotifier {
  final SupabaseService _api;

  ClientesViewModel(this._api);

  bool _loading = false;
  String? _error;
  List<dynamic> _items = [];
  int _total = 0;
  String _busqueda = '';
  int _page = 0;
  static const _pageSize = 50;

  bool get loading => _loading;
  String? get error => _error;
  List<dynamic> get items => _items;
  int get total => _total;
  String get busqueda => _busqueda;
  int get page => _page;
  bool get hasMore => (_page + 1) * _pageSize < _total;

  void setBusqueda(String q) {
    _busqueda = q;
    _page = 0;
    loadClientes();
  }

  void nextPage() {
    if (hasMore) {
      _page++;
      loadClientes(append: true);
    }
  }

  Future<void> loadClientes({bool append = false}) async {
    _loading = true;
    _error = null;
    if (!append) notifyListeners();

    try {
      final result = await _api.getAllClientes(
        limite: _pageSize,
        offset: _page * _pageSize,
        busqueda: _busqueda.isNotEmpty ? _busqueda : null,
      );
      _total = result['total'] as int? ?? 0;
      final newItems = result['items'] as List<dynamic>? ?? [];
      if (append) {
        _items.addAll(newItems);
      } else {
        _items = newItems;
      }
    } catch (e) {
      _error = 'Error al cargar clientes: $e';
    }

    _loading = false;
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> getSolicitudes(String documento) async {
    return await _api.getClienteSolicitudes(documento);
  }

  Future<Map<String, dynamic>?> getDetalle(String dni) async {
    return await _api.getClienteByDni(dni);
  }
}
