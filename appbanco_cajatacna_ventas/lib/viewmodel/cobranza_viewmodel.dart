import 'package:flutter/foundation.dart';
import '../model/cartera_vencida.dart';
import '../services/supabase_service.dart';

class CobranzaViewModel extends ChangeNotifier {
  final SupabaseService _api;

  CobranzaViewModel(this._api);

  List<CarteraVencida> _cartera = [];
  List<CarteraVencida> get cartera => _cartera;

  List<GestionCobranza> _gestiones = [];
  List<GestionCobranza> get gestiones => _gestiones;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  double get totalVencido => _cartera.fold(0.0, (s, c) => s + c.saldoVencido);

  List<CarteraVencida> get amarillas => _cartera.where((c) => c.diasMora <= 30).toList();
  List<CarteraVencida> get naranjas => _cartera.where((c) => c.diasMora > 30 && c.diasMora <= 60).toList();
  List<CarteraVencida> get rojas => _cartera.where((c) => c.diasMora > 60).toList();

  Future<void> loadCartera() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getCarteraVencida();
      _cartera = data.map((j) => CarteraVencida.fromJson(j)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadGestiones(String carteraId) async {
    try {
      final data = await _api.getGestiones(carteraId);
      _gestiones = data.map((j) => GestionCobranza.fromJson(j)).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> registrarGestion(
    String carteraId,
    String tipo,
    String resultado, {
    double montoPagado = 0,
    String? fechaCompromiso,
    double montoComprometido = 0,
    String? observaciones,
    double? latitud,
    double? longitud,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _api.crearGestion({
        'cartera_id': carteraId,
        'tipo_gestion': tipo,
        'resultado': resultado,
        'monto_pagado': montoPagado,
        'fecha_compromiso': fechaCompromiso,
        'monto_comprometido': montoComprometido,
        'observaciones': observaciones,
        'latitud': latitud,
        'longitud': longitud,
      });
      if (resultado == 'pago_parcial' && montoPagado > 0) {
        final items = _cartera.where((c) => c.id == carteraId);
        if (items.isNotEmpty) {
          final nuevoSaldo = items.first.saldoVencido - montoPagado;
          if (nuevoSaldo > 0) {
            await _api.actualizarSaldoVencido(carteraId, nuevoSaldo);
          }
        }
      }
      await loadCartera();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
