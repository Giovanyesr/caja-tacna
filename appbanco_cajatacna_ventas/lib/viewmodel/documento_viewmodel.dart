import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../model/documento_solicitud.dart';
import '../services/supabase_service.dart';

class DocumentoViewModel extends ChangeNotifier {
  final SupabaseService _api;

  DocumentoViewModel(this._api);

  List<DocumentoSolicitud> _documentos = [];
  List<DocumentoSolicitud> get documentos => _documentos;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get todosObligatoriosListos {
    final obligatorios = DocumentoSolicitud.obligatorios;
    for (final tipo in obligatorios) {
      final doc = _documentos.where((d) => d.tipoDocumento == tipo);
      if (doc.isEmpty || !doc.any((d) => d.listo)) return false;
    }
    return true;
  }

  int get totalDocumentos => _documentos.length;
  int get documentosListos => _documentos.where((d) => d.listo).length;
  int get documentosPendientes => _documentos.where((d) => !d.listo).length;

  Future<void> loadDocumentos(String solicitudId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getDocumentos(solicitudId);
      _documentos = data.map((j) => DocumentoSolicitud.fromJson(j)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> subirDocumento(String solicitudId, String tipo, File archivo) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final nitidez = _calcularNitidez(archivo);
      final archivoComprimido = await _comprimir(archivo);
      final path = 'documentos-solicitudes/$solicitudId/$tipo.jpg';
      await _api.uploadDocumento(path, archivoComprimido);
      final storagePath = path;
      final doc = await _api.crearDocumento({
        'solicitud_id': solicitudId,
        'tipo_documento': tipo,
        'storage_path': storagePath,
        'nombre_original': archivo.path.split('/').last.split('\\').last,
        'tamano_bytes': archivoComprimido.lengthSync(),
        'nitidez_score': nitidez,
        'estado': 'listo',
      });
      if (tipo == 'firma_cliente') {
        await _api.updateSolicitud(solicitudId, {'datos_veraces': true});
      }
      final id = doc['id'] as String;
      await loadDocumentos(solicitudId);
      return id;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> getDocumentoUrl(String storagePath) async {
    return _api.getDocumentoUrl(storagePath);
  }

  Future<bool> eliminarDocumento(String docId, String storagePath) async {
    try {
      await _api.eliminarDocumentoStorage(storagePath);
      await _api.eliminarDocumentoDb(docId);
      _documentos.removeWhere((d) => d.id == docId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  double _calcularNitidez(File archivo) {
    try {
      final bytes = archivo.readAsBytesSync();
      if (bytes.length < 100) return 0;
      double sum = 0;
      final sampleSize = min(bytes.length, 5000);
      for (int i = 0; i < sampleSize - 2; i++) {
        final diff = (bytes[i] - bytes[i + 1]).abs();
        sum += diff;
      }
      final score = (sum / sampleSize) * 100;
      return score.clamp(0, 100);
    } catch (_) {
      return 50;
    }
  }

  Future<File> _comprimir(File archivo) async {
    final bytes = await archivo.readAsBytes();
    if (bytes.length <= 800 * 1024) return archivo;
    final dir = archivo.parent;
    final name = archivo.uri.pathSegments.last.replaceAll(RegExp(r'\.[^.]+$'), '');
    final compressedPath = '${dir.path}\\${name}_compressed.jpg';
    try {
      final original = img.decodeImage(bytes);
      if (original == null) return archivo;
      for (int quality = 85; quality >= 10; quality -= 15) {
        final compressed = File(compressedPath);
        await compressed.writeAsBytes(img.encodeJpg(original, quality: quality));
        if (compressed.lengthSync() <= 800 * 1024) return compressed;
      }
      final fallback = File(compressedPath);
      await fallback.writeAsBytes(img.encodeJpg(original, quality: 10));
      return fallback;
    } catch (_) {
      return archivo;
    }
  }

  void limpiar() {
    _documentos = [];
    _errorMessage = null;
    notifyListeners();
  }
}
