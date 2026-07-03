import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class TransmisionViewModel extends ChangeNotifier {
  final SupabaseService _api;

  TransmisionViewModel(this._api);

  bool _isTransmitiendo = false;
  bool get isTransmitiendo => _isTransmitiendo;

  int _pasoActual = 0;
  int get pasoActual => _pasoActual;

  String? _numeroExpediente;
  String? get numeroExpediente => _numeroExpediente;

  String? _tiempoEstimado;
  String? get tiempoEstimado => _tiempoEstimado;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _completado = false;
  bool get completado => _completado;

  bool _huboError = false;
  bool get huboError => _huboError;

  String? _estadoInicial;
  String? get estadoInicial => _estadoInicial;

  RealtimeChannel? _channel;

  static const pasos = [
    'Validando datos',
    'Subiendo documentos',
    'Registrando en sistema central',
    'Asignando expediente',
    'Solicitud enviada',
  ];

  static const _obligatorios = [
    'dni_anverso', 'dni_reverso', 'foto_negocio', 'foto_asesor_cliente',
  ];

  Future<Map<String, String?>?> validarPrevio(String solicitudId) async {
    final errores = <String, String?>{};
    try {
      final solicitud = await _api.updateSolicitud(solicitudId, {});
      _estadoInicial = solicitud['estado'] as String?;
      final docs = await _api.getDocumentos(solicitudId);
      for (final tipo in _obligatorios) {
        final found = docs.where((d) => d['tipo_documento'] == tipo);
        if (found.isEmpty || found.first['estado'] != 'listo') {
          errores[tipo] = 'Documento $tipo no está listo';
        }
      }
      if (solicitud['datos_veraces'] != true) {
        errores['firma'] = 'Firma del cliente pendiente';
      }
      if (solicitud['estado'] == 'borrador') {
        errores['formulario'] = 'Formulario incompleto (borrador)';
      }
    } catch (e) {
      errores['general'] = 'Error al validar: $e';
    }
    return errores.isEmpty ? null : errores;
  }

  Future<bool> transmitir(String solicitudId, int docsCount) async {
    _isTransmitiendo = true;
    _completado = false;
    _huboError = false;
    _pasoActual = 0;
    _errorMessage = null;
    notifyListeners();

    for (int i = 0; i < pasos.length; i++) {
      _pasoActual = i;
      notifyListeners();
      final delay = Duration(milliseconds: 800 + (i == 1 ? docsCount * 300 : 0));
      await Future.delayed(delay);
      if (i == 2) {
        await _api.updateSolicitud(solicitudId, {
          'estado': 'recibido_comite',
          'pendiente_sync': false,
        });
      }
      if (i == 3) {
        if (_estadoInicial == 'enviado' || _estadoInicial == 'recibido_comite') {
          await _api.updateSolicitud(solicitudId, {
            'estado': 'en_evaluacion',
          });
        } else {
          final numExp = 'EXP-${DateTime.now().millisecondsSinceEpoch.toString().substring(4)}';
          _numeroExpediente = numExp;
          await _api.updateSolicitud(solicitudId, {
            'numero_expediente': numExp,
            'estado': 'enviado',
          });
        }
      }
    }

    _tiempoEstimado = '${(2 + (docsCount * 0.5)).round()} min';
    _completado = true;
    _isTransmitiendo = false;
    notifyListeners();
    return true;
  }

  void suscribirseRealtime(String solicitudId, void Function(Map<String, dynamic> payload) onCambio) {
    _channel = _api.suscribirSolicitud(solicitudId, onCambio);
  }

  void cancelarSuscripcion() {
    _channel?.unsubscribe();
    _channel = null;
  }

  void reset() {
    _isTransmitiendo = false;
    _pasoActual = 0;
    _numeroExpediente = null;
    _tiempoEstimado = null;
    _errorMessage = null;
    _completado = false;
    _huboError = false;
    notifyListeners();
  }

  @override
  void dispose() {
    cancelarSuscripcion();
    super.dispose();
  }
}
