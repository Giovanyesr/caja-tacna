import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

class ProductividadAsesor {
  final String asesorId;
  final String codigoAsesor;
  final String rol;
  final String agenciaNombre;
  final int enviadas;
  final int aprobadas;
  final int desembolsadas;
  final double montoTotal;
  final int totalEfectivas;
  final int totalEnviadas;

  ProductividadAsesor({
    required this.asesorId, required this.codigoAsesor, required this.rol,
    required this.agenciaNombre, required this.enviadas, required this.aprobadas,
    required this.desembolsadas, required this.montoTotal,
    required this.totalEfectivas, required this.totalEnviadas,
  });

  double get tasaAprobacion => totalEnviadas > 0 ? (totalEfectivas * 100 / totalEnviadas) : 0;

  factory ProductividadAsesor.fromJson(Map<String, dynamic> json) {
    return ProductividadAsesor(
      asesorId: json['asesor_id'] as String? ?? '',
      codigoAsesor: json['codigo_asesor'] as String? ?? '',
      rol: json['rol'] as String? ?? 'asesor',
      agenciaNombre: json['agencia_nombre'] as String? ?? '',
      enviadas: int.tryParse(json['enviadas']?.toString() ?? '0') ?? 0,
      aprobadas: int.tryParse(json['aprobadas']?.toString() ?? '0') ?? 0,
      desembolsadas: int.tryParse(json['desembolsadas']?.toString() ?? '0') ?? 0,
      montoTotal: double.tryParse(json['monto_total']?.toString() ?? '0') ?? 0,
      totalEfectivas: int.tryParse(json['total_efectivas']?.toString() ?? '0') ?? 0,
      totalEnviadas: int.tryParse(json['total_enviadas']?.toString() ?? '0') ?? 0,
    );
  }
}

class SupervisionViewModel extends ChangeNotifier {
  final SupabaseService _api;

  SupervisionViewModel(this._api);

  List<ProductividadAsesor> _productividad = [];
  List<ProductividadAsesor> get productividad => _productividad;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  double get montoTotalAgencia => _productividad.fold(0.0, (s, p) => s + p.montoTotal);
  int get totalEnviadas => _productividad.fold(0, (s, p) => s + p.enviadas);
  int get totalAprobadas => _productividad.fold(0, (s, p) => s + p.aprobadas);
  int get totalDesembolsadas => _productividad.fold(0, (s, p) => s + p.desembolsadas);
  int get totalAsesores => _productividad.length;

  double get tasaAprobacionGlobal => totalEnviadas > 0 ? totalAprobadas * 100 / totalEnviadas : 0;

  Future<void> loadProductividad() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final rows = await _api.client.from('vw_productividad_asesores').select('*');
      _productividad = (rows as List).map((r) => ProductividadAsesor.fromJson(Map<String, dynamic>.from(r))).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  ProductividadAsesor? get mejorAsesor {
    if (_productividad.isEmpty) return null;
    return _productividad.fold<ProductividadAsesor?>(null, (mejor, p) {
      if (mejor == null || p.aprobadas > mejor.aprobadas) return p;
      return mejor;
    });
  }
}
