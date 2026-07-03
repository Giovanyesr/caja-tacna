import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/documento_solicitud.dart';
import '../../viewmodel/documento_viewmodel.dart';
import '../../ui/components/firma_pad_dialog.dart';
import 'camera_capture_screen.dart';
import 'documento_viewer_screen.dart';

class DocumentosScreen extends StatefulWidget {
  final String solicitudId;
  const DocumentosScreen({super.key, required this.solicitudId});

  @override
  State<DocumentosScreen> createState() => _DocumentosScreenState();
}

class _DocumentosScreenState extends State<DocumentosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentoViewModel>().loadDocumentos(widget.solicitudId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DocumentoViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Documentos')),
      body: Column(
        children: [
          _buildProgressBar(vm),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildGrid(vm),
          ),
          _buildBottomBar(vm),
        ],
      ),
    );
  }

  Widget _buildProgressBar(DocumentoViewModel vm) {
    final total = DocumentoSolicitud.todos.length;
    final listos = vm.documentosListos;
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey[900],
      child: Row(
        children: [
          Text('$listos/$total documentos',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: total > 0 ? listos / total : 0,
                backgroundColor: Colors.grey[800],
                valueColor: AlwaysStoppedAnimation<Color>(
                  vm.todosObligatoriosListos ? Colors.green : Colors.orange,
                ),
                minHeight: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(DocumentoViewModel vm) {
    final tipos = TipoDocumentoInfo.todos;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: tipos.length,
      itemBuilder: (_, i) {
        final tipo = tipos[i];
        final doc = vm.documentos.where((d) => d.tipoDocumento == tipo.key).toList();
        final existente = doc.isNotEmpty ? doc.first : null;
        return _DocCard(
          tipo: tipo,
          documento: existente,
          onTap: () => _accion(vm, tipo, existente),
        );
      },
    );
  }

  Future<void> _accion(DocumentoViewModel vm, TipoDocumentoInfo tipo, DocumentoSolicitud? existente) async {
    if (existente != null && existente.listo) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentoViewerScreen(
        documento: existente,
        solicitudId: widget.solicitudId,
      )));
      return;
    }
    
    File? archivo;
    if (tipo.key == 'firma_cliente') {
      archivo = await showDialog<File>(
        context: context,
        builder: (_) => const FirmaPadDialog(),
      );
    } else {
      archivo = await Navigator.push<File>(
        context,
        MaterialPageRoute(builder: (_) => CameraCaptureScreen(tipoDocumento: tipo.key)),
      );
    }
    
    if (archivo != null && mounted) {
      await vm.subirDocumento(widget.solicitudId, tipo.key, archivo);
    }
  }

  Widget _buildBottomBar(DocumentoViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        border: Border(top: BorderSide(color: Colors.grey[800]!)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.send),
          label: Text(vm.todosObligatoriosListos
              ? 'Todos los documentos listos'
              : 'Faltan documentos obligatorios'),
          style: ElevatedButton.styleFrom(
            backgroundColor: vm.todosObligatoriosListos ? Colors.green : Colors.grey[700],
          ),
          onPressed: vm.todosObligatoriosListos
              ? () => Navigator.pop(context, true)
              : null,
        ),
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  final TipoDocumentoInfo tipo;
  final DocumentoSolicitud? documento;
  final VoidCallback onTap;

  const _DocCard({required this.tipo, this.documento, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final listo = documento?.listo ?? false;
    final color = listo ? Colors.green : (tipo.obligatorio ? Colors.red : Colors.grey);
    return Card(
      color: listo ? Colors.green.withAlpha(15) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                listo ? Icons.check_circle : Icons.cloud_upload,
                size: 36,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(tipo.label, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  listo ? 'LISTO' : (tipo.obligatorio ? 'OBLIGATORIO' : 'OPCIONAL'),
                  style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
