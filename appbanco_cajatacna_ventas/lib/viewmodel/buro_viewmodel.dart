import 'package:flutter/foundation.dart';
import '../model/consulta_buro.dart';
import '../services/supabase_service.dart';

class BuroViewModel extends ChangeNotifier {
  final SupabaseService _api;

  BuroViewModel(this._api);

  ConsultaBuro? _ultimaConsulta;
  ConsultaBuro? get ultimaConsulta => _ultimaConsulta;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _consentimientoFirmado = false;
  bool get consentimientoFirmado => _consentimientoFirmado;

  Future<ConsultaBuro?> buscarConsultaReciente(String documento) async {
    try {
      final data = await _api.getConsultasBuro(documento);
      if (data.isNotEmpty) {
        final consulta = ConsultaBuro.fromJson(data.first);
        if (consulta.puedeReutilizar) return consulta;
      }
    } catch (_) {}
    return null;
  }

  Future<void> firmarConsentimiento() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _consentimientoFirmado = true;
    notifyListeners();
  }

  Future<ConsultaBuro?> consultar(String documento, String? nombreCliente) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 3));

    final lastChar = documento.isNotEmpty ? documento.substring(documento.length - 1) : '';
    final ultimoDigito = int.tryParse(lastChar) ?? 0;

    String calif = 'A';
    bool enListaNegra = false;
    int entidades = 0;
    double deuda = 0.0;
    int mora = 0;

    switch (ultimoDigito) {
      case 0:
        calif = 'A';
        enListaNegra = false;
        entidades = 1;
        deuda = 4500.0;
        mora = 0;
        break;
      case 1:
        calif = 'A';
        enListaNegra = false;
        entidades = 2;
        deuda = 12000.0;
        mora = 0;
        break;
      case 2:
        calif = 'B'; // CPP
        enListaNegra = false;
        entidades = 2;
        deuda = 18000.0;
        mora = 15;
        break;
      case 3:
        calif = 'A';
        enListaNegra = false;
        entidades = 0;
        deuda = 0.0;
        mora = 0;
        break;
      case 4:
        calif = 'D'; // DUDOSO
        enListaNegra = false;
        entidades = 3;
        deuda = 25000.0;
        mora = 95;
        break;
      case 5:
        calif = 'C'; // DEFICIENTE
        enListaNegra = false;
        entidades = 2;
        deuda = 16000.0;
        mora = 45;
        break;
      case 6:
        calif = 'A';
        enListaNegra = false;
        entidades = 1;
        deuda = 6000.0;
        mora = 0;
        break;
      case 7:
        calif = 'E'; // PERDIDA
        enListaNegra = true;
        entidades = 4;
        deuda = 40000.0;
        mora = 210;
        break;
      case 8:
        calif = 'B'; // CPP
        enListaNegra = false;
        entidades = 1;
        deuda = 9000.0;
        mora = 20;
        break;
      case 9:
        calif = 'A';
        enListaNegra = false;
        entidades = 2;
        deuda = 14000.0;
        mora = 0;
        break;
      default:
        calif = 'A';
        enListaNegra = false;
        entidades = 0;
        deuda = 0.0;
        mora = 0;
    }

    String? interpretacion;
    if (enListaNegra) {
      interpretacion = 'El cliente aparece en listas de restricción del sistema financiero (PERDIDA, $entidades entidades, deuda total de S/ ${deuda.toStringAsFixed(0)}, mora de $mora días). No es posible continuar la evaluación.';
    } else if (calif == 'A') {
      interpretacion = 'El cliente tiene historial en $entidades entidades con deuda total de S/ ${deuda.toStringAsFixed(0)}. Sin mora histórica. Recomendación: proceder con la evaluación.';
    } else if (calif == 'B') {
      interpretacion = 'El cliente tiene calificación CPP en $entidades entidades con deuda de S/ ${deuda.toStringAsFixed(0)}. Mora de $mora días. Recomendación: evaluar con garantías adicionales o reajuste de monto.';
    } else if (calif == 'C') {
      interpretacion = 'El cliente tiene calificación DEFICIENTE en $entidades entidades con deuda de S/ ${deuda.toStringAsFixed(0)}. Mora de $mora días. Recomendación: requiere análisis especial de riesgo.';
    } else if (calif == 'D') {
      interpretacion = 'El cliente tiene calificación DUDOSO en $entidades entidades con deuda total de S/ ${deuda.toStringAsFixed(0)} y mora de $mora días. Recomendación: no procede otorgamiento.';
    } else {
      interpretacion = 'El cliente presenta historial en $entidades entidades con deuda total de S/ ${deuda.toStringAsFixed(0)} y mora de $mora días. Calificación SBS: $calif.';
    }

    try {
      final result = await _api.crearConsultaBuro({
        'documento': documento,
        'nombre_cliente': nombreCliente,
        'calificacion_sbs': enListaNegra ? null : calif,
        'entidades_deuda': entidades,
        'deuda_total': deuda,
        'mayor_deuda': deuda * 0.6,
        'dias_mayor_mora': mora,
        'interpretacion': interpretacion,
        'en_lista_negra': enListaNegra,
        'motivo_bloqueo': enListaNegra ? 'Registrado en lista de inhabilitados SBS' : null,
        'consentimiento_ok': _consentimientoFirmado,
      });
      _ultimaConsulta = ConsultaBuro.fromJson(result);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return _ultimaConsulta;
  }

  void reset() {
    _ultimaConsulta = null;
    _consentimientoFirmado = false;
    _errorMessage = null;
    notifyListeners();
  }
}
