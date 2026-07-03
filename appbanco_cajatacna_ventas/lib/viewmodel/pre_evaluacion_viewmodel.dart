import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class PreEvaluacionViewModel extends ChangeNotifier {
  // ignore: unused_field
  final SupabaseService _api;

  PreEvaluacionViewModel(this._api);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _resultado;
  String? get resultado => _resultado;

  String? _mensajeResultado;
  String? get mensajeResultado => _mensajeResultado;

  double? _puntaje;
  double? get puntaje => _puntaje;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> preEvaluar(Map<String, dynamic> data) async {
    _isLoading = true;
    _resultado = null;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final ingreso = (data['ingreso_estimado'] as double?) ?? 0;
    final monto = (data['monto_solicitado'] as double?) ?? 0;
    final antiguedad = (data['antiguedad_anos'] as int?) ?? 0;
    final ratio = ingreso > 0 ? monto / ingreso : 99;

    if (ratio > 10 || antiguedad < 1) {
      _resultado = 'NO_PROCEDE';
      _mensajeResultado = 'No cumple condiciones';
      _puntaje = 15.0;
    } else if (ratio > 5) {
      _resultado = 'REVISAR';
      _mensajeResultado = 'Requiere análisis adicional';
      _puntaje = 45.0;
    } else {
      _resultado = 'APTO';
      _mensajeResultado = 'Puede continuar la evaluación';
      _puntaje = 75.0;
    }

    _isLoading = false;
    notifyListeners();
  }

  void reset() {
    _resultado = null;
    _mensajeResultado = null;
    _puntaje = null;
    _errorMessage = null;
    notifyListeners();
  }
}
