import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class CarteraViewModel extends ChangeNotifier {
  final SupabaseService _api;

  CarteraViewModel(this._api);

  bool _loading = false;
  String? _error;
  List<dynamic> _items = [];
  int _total = 0;
  int _page = 0;
  String _busqueda = '';
  int? _diasMin;
  int? _diasMax;
  static const _pageSize = 50;

  bool get loading => _loading;
  String? get error => _error;
  List<dynamic> get items => _items;
  int get total => _total;
  String get busqueda => _busqueda;
  int? get diasMin => _diasMin;
  int? get diasMax => _diasMax;
  bool get hasMore => (_page + 1) * _pageSize < _total;

  double get totalSaldoVencido => _items.fold<double>(0, (s, i) => s + ((i as Map)['saldo_vencido'] as num? ?? 0).toDouble());
  double get totalMontoOriginal => _items.fold<double>(0, (s, i) => s + ((i as Map)['monto_original'] as num? ?? 0).toDouble());
  double get moraPromedio {
    if (_items.isEmpty) return 0;
    return _items.fold<double>(0, (s, i) => s + ((i as Map)['dias_mora'] as num? ?? 0).toDouble()) / _items.length;
  }

  void setBusqueda(String q) {
    _busqueda = q;
    _page = 0;
    loadCartera();
  }

  void setDiasRango(int? min, int? max) {
    _diasMin = min;
    _diasMax = max;
    _page = 0;
    loadCartera();
  }

  void limpiarFiltros() {
    _busqueda = '';
    _diasMin = null;
    _diasMax = null;
    _page = 0;
    loadCartera();
  }

  void nextPage() {
    if (hasMore) {
      _page++;
      loadCartera(append: true);
    }
  }

  Future<void> loadCartera({bool append = false}) async {
    _loading = true;
    _error = null;
    if (!append) notifyListeners();

    try {
      final result = await _api.getCarteraVencida(
        limite: _pageSize,
        offset: _page * _pageSize,
      );
      _total = result['total'] as int? ?? 0;
      final newItems = result['items'] as List<dynamic>? ?? [];
      List<dynamic> filtered = newItems;
      if (_busqueda.isNotEmpty) {
        final q = _busqueda.toLowerCase();
        filtered = newItems.where((i) {
          final item = i as Map<String, dynamic>;
          final pc = item['perfiles_clientes'] as Map<String, dynamic>?;
          final nombre = pc?['nombres']?.toString().toLowerCase() ?? '';
          final apellido = pc?['apellidos']?.toString().toLowerCase() ?? '';
          final dni = pc?['dni']?.toString() ?? '';
          return nombre.contains(q) || apellido.contains(q) || dni.contains(q);
        }).toList();
      }
      if (_diasMin != null) {
        filtered = filtered.where((i) => ((i as Map)['dias_mora'] as num? ?? 0) >= _diasMin!).toList();
      }
      if (_diasMax != null) {
        filtered = filtered.where((i) => ((i as Map)['dias_mora'] as num? ?? 0) <= _diasMax!).toList();
      }
      if (append) {
        _items.addAll(filtered);
      } else {
        _items = filtered;
      }
    } catch (e) {
      _error = 'Error al cargar cartera: $e';
    }

    _loading = false;
    notifyListeners();
  }
}
