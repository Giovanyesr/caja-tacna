import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../model/documento_solicitud.dart';

class CameraCaptureScreen extends StatefulWidget {
  final String tipoDocumento;
  const CameraCaptureScreen({super.key, required this.tipoDocumento});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
  File? _imagen;
  bool _cargando = false;
  String? _mensajeNitidez;

  final _picker = ImagePicker();

  String get _titulo {
    final info = TipoDocumentoInfo.todos.where((t) => t.key == widget.tipoDocumento);
    return info.isNotEmpty ? info.first.label : widget.tipoDocumento;
  }

  Future<void> _tomarFoto() async {
    setState(() => _cargando = true);
    try {
      final xfile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (xfile != null) {
        final file = File(xfile.path);
        final score = _calcularNitidez(file);
        setState(() {
          _imagen = file;
          _mensajeNitidez = score < 30
              ? 'Foto borrosa. ¿Deseas retomarla?'
              : null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _elegirGaleria() async {
    setState(() => _cargando = true);
    try {
      final xfile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (xfile != null) {
        setState(() => _imagen = File(xfile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  double _calcularNitidez(File archivo) {
    try {
      final bytes = archivo.readAsBytesSync();
      if (bytes.length < 100) return 0;
      double sum = 0;
      final sampleSize = bytes.length > 10000 ? 5000 : bytes.length ~/ 2;
      for (int i = 0; i < sampleSize - 2; i++) {
        sum += (bytes[i] - bytes[i + 1]).abs();
      }
      return (sum / sampleSize) * 100;
    } catch (_) {
      return 50;
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = TipoDocumentoInfo.todos.where((t) => t.key == widget.tipoDocumento).firstOrNull;
    final guia = info != null
        ? 'Coloca el ${info.label} dentro del marco'
        : 'Toma la foto del documento';

    return Scaffold(
      appBar: AppBar(title: Text(_titulo)),
      body: Column(
        children: [
          Expanded(
            child: _imagen != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_imagen!, fit: BoxFit.contain),
                      if (_mensajeNitidez != null)
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Card(
                            color: Colors.red.withAlpha(200),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(_mensajeNitidez!,
                                        style: const TextStyle(color: Colors.white)),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _imagen = null;
                                      _mensajeNitidez = null;
                                    }),
                                    child: const Text('Retomar',
                                        style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : _buildPreview(guia),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildPreview(String guia) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt, size: 64, color: Colors.white24),
                const SizedBox(height: 16),
                Text(guia, textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 14)),
              ],
            ),
          ),
          // Marco guía superpuesto
          Center(
            child: Container(
              width: 250,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        border: Border(top: BorderSide(color: Colors.grey[800]!)),
      ),
      child: _imagen != null
          ? Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _imagen = null;
                      _mensajeNitidez = null;
                    }),
                    child: const Text('Retomar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, _imagen),
                    child: const Text('Usar foto'),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: _cargando
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.camera_alt),
                    label: const Text('Cámara'),
                    onPressed: _cargando ? null : _tomarFoto,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galería'),
                    onPressed: _cargando ? null : _elegirGaleria,
                  ),
                ),
              ],
            ),
    );
  }
}
