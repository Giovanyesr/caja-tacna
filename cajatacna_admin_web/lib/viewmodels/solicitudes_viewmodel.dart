import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class SolicitudesViewModel extends ChangeNotifier {
  final SupabaseService _api;

  SolicitudesViewModel(this._api);

  bool _loading = false;
  String? _error;
  List<dynamic> _items = [];
  int _total = 0;
  String? _filtroEstado;
  String _busqueda = '';
  DateTime? _fechaDesde;
  DateTime? _fechaHasta;
  int _page = 0;
  static const _pageSize = 50;

  bool get loading => _loading;
  String? get error => _error;
  List<dynamic> get items => _items;
  int get total => _total;
  String? get filtroEstado => _filtroEstado;
  String get busqueda => _busqueda;
  DateTime? get fechaDesde => _fechaDesde;
  DateTime? get fechaHasta => _fechaHasta;
  bool get hasMore => (_page + 1) * _pageSize < _total;

  void setFiltro(String? estado) {
    _filtroEstado = estado;
    _page = 0;
    loadSolicitudes();
  }

  void setBusqueda(String q) {
    _busqueda = q;
    _page = 0;
    loadSolicitudes();
  }

  void setFechaDesde(DateTime? d) {
    _fechaDesde = d;
    _page = 0;
    loadSolicitudes();
  }

  void setFechaHasta(DateTime? d) {
    _fechaHasta = d;
    _page = 0;
    loadSolicitudes();
  }

  void limpiarFiltros() {
    _filtroEstado = null;
    _busqueda = '';
    _fechaDesde = null;
    _fechaHasta = null;
    _page = 0;
    loadSolicitudes();
  }

  void nextPage() {
    if (hasMore) {
      _page++;
      loadSolicitudes(append: true);
    }
  }

  Future<void> loadSolicitudes({bool append = false}) async {
    _loading = true;
    _error = null;
    if (!append) notifyListeners();

    try {
      final result = await _api.getAllSolicitudes(
        estado: _filtroEstado,
        busqueda: _busqueda.isNotEmpty ? _busqueda : null,
        fechaDesde: _fechaDesde,
        fechaHasta: _fechaHasta,
        limite: _pageSize,
        offset: _page * _pageSize,
      );
      _total = result['total'] as int? ?? 0;
      final newItems = result['items'] as List<dynamic>? ?? [];
      if (append) {
        _items.addAll(newItems);
      } else {
        _items = newItems;
      }
    } catch (e) {
      _error = 'Error al cargar solicitudes: $e';
    }

    _loading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> getDetalle(String id) async {
    return await _api.getSolicitudDetalle(id);
  }
}
