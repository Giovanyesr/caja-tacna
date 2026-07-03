import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class HomeViewModel extends ChangeNotifier {
  final SupabaseService _api;

  HomeViewModel(this._api);

  String _clientName = '';
  double _savingsBalance = 0.0;
  double _creditCardDebt = 0.0;
  List<Map<String, dynamic>> _cuentas = [];
  List<Map<String, dynamic>> _tarjetas = [];
  List<Map<String, dynamic>> _ultimasTransferencias = [];
  List<Map<String, dynamic>> _ultimosPagos = [];
  List<Map<String, dynamic>> _ultimosDesembolsos = [];
  bool _loading = false;
  String? _error;

  String get clientName => _clientName;
  double get savingsBalance => _savingsBalance;
  double get creditCardDebt => _creditCardDebt;
  List<Map<String, dynamic>> get cuentas => _cuentas;
  List<Map<String, dynamic>> get tarjetas => _tarjetas;
  List<Map<String, dynamic>> get ultimasTransferencias => _ultimasTransferencias;
  List<Map<String, dynamic>> get ultimosPagos => _ultimosPagos;
  List<Map<String, dynamic>> get ultimosDesembolsos => _ultimosDesembolsos;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadDashboard() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _api.getDashboard();
      _clientName = data['nombre'] as String? ?? '';

      _cuentas = (data['cuentas_ahorro'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];
      if (_cuentas.isNotEmpty) {
        _savingsBalance = (_cuentas[0]['saldo'] as num?)?.toDouble() ?? 0.0;
      }

      _tarjetas = (data['tarjetas_credito'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];
      if (_tarjetas.isNotEmpty) {
        _creditCardDebt = (_tarjetas[0]['saldo_deuda'] as num?)?.toDouble() ?? 0.0;
      }

      _ultimasTransferencias = (data['ultimas_transferencias'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];
      _ultimosPagos = (data['ultimos_pagos'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];
      _ultimosDesembolsos = (data['ultimos_desembolsos'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];
    } catch (e) {
      _error = 'Error al cargar datos: ${e.toString()}';
      _clientName = '';
      _savingsBalance = 0.0;
      _creditCardDebt = 0.0;
      _cuentas = [];
      _tarjetas = [];
      _ultimasTransferencias = [];
      _ultimosPagos = [];
      _ultimosDesembolsos = [];
    }

    _loading = false;
    notifyListeners();
  }
}
