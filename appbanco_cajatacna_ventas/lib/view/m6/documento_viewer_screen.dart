import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:photo_view/photo_view.dart';
import '../../model/documento_solicitud.dart';
import '../../viewmodel/documento_viewmodel.dart';
import 'camera_capture_screen.dart';

class DocumentoViewerScreen extends StatefulWidget {
  final DocumentoSolicitud documento;
  final String solicitudId;
  const DocumentoViewerScreen({super.key, required this.documento, required this.solicitudId});

  @override
  State<DocumentoViewerScreen> createState() => _DocumentoViewerScreenState();
}

class _DocumentoViewerScreenState extends State<DocumentoViewerScreen> {
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _cargarUrl();
  }

  Future<void> _cargarUrl() async {
    final vm = context.read<DocumentoViewModel>();
    final url = await vm.getDocumentoUrl(widget.documento.storagePath);
    if (url != null && mounted) setState(() => _imageUrl = url);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DocumentoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.documento.tipoLabel),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Retomar foto',
            onPressed: () => _retomar(vm),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _eliminar(vm),
          ),
        ],
      ),
      body: Center(
        child: _imageUrl != null
            ? PhotoView(
                imageProvider: NetworkImage(_imageUrl!),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                backgroundDecoration: const BoxDecoration(color: Colors.black),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Cargando imagen...'),
                ],
              ),
      ),
    );
  }

  Future<void> _retomar(DocumentoViewModel vm) async {
    final archivo = await Navigator.push<File>(
      context,
      MaterialPageRoute(builder: (_) => CameraCaptureScreen(
        tipoDocumento: widget.documento.tipoDocumento,
      )),
    );
    if (archivo != null && mounted) {
      await vm.eliminarDocumento(widget.documento.id, widget.documento.storagePath);
      await vm.subirDocumento(widget.solicitudId, widget.documento.tipoDocumento, archivo);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _eliminar(DocumentoViewModel vm) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar documento'),
        content: Text('¿Eliminar ${widget.documento.tipoLabel}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final ok = await vm.eliminarDocumento(widget.documento.id, widget.documento.storagePath);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ok ? 'Documento eliminado' : 'Error al eliminar')),
        );
        if (ok) Navigator.pop(context);
      }
    }
  }
}
