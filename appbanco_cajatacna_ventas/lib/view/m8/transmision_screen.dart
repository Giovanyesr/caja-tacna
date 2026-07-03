import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../viewmodel/transmision_viewmodel.dart';

class TransmisionScreen extends StatefulWidget {
  final String solicitudId;
  const TransmisionScreen({super.key, required this.solicitudId});

  @override
  State<TransmisionScreen> createState() => _TransmisionScreenState();
}

class _TransmisionScreenState extends State<TransmisionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _iniciar());
  }

  Future<void> _iniciar() async {
    final vm = context.read<TransmisionViewModel>();
    final errores = await vm.validarPrevio(widget.solicitudId);
    if (!mounted) return;
    if (errores != null && errores.isNotEmpty) {
      _mostrarErrores(errores);
      return;
    }
    vm.suscribirseRealtime(widget.solicitudId, (payload) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Estado actualizado: ${payload['estado'] ?? ''}')),
        );
      }
    });
    final api = context.read<SupabaseService>();
    int docsCount = 0;
    try {
      final list = await api.getDocumentos(widget.solicitudId);
      docsCount = list.length;
    } catch (_) {
      docsCount = 4;
    }
    await vm.transmitir(widget.solicitudId, docsCount);
    if (mounted && vm.completado) {
      vm.cancelarSuscripcion();
    }
  }

  void _mostrarErrores(Map<String, String?> errores) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Error de validación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: errores.entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(e.value ?? e.key, style: const TextStyle(fontSize: 13))),
              ],
            ),
          )).toList(),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Volver'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransmisionViewModel>();

    return PopScope(
      canPop: !vm.isTransmitiendo,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transmisión'),
          automaticallyImplyLeading: !vm.isTransmitiendo,
        ),
        body: vm.completado
            ? _buildCompletado(vm)
            : _buildProgreso(vm),
      ),
    );
  }

  Widget _buildProgreso(TransmisionViewModel vm) {
    final pasos = TransmisionViewModel.pasos;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Transmitiendo solicitud...',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ...List.generate(pasos.length, (i) {
            final isActive = i == vm.pasoActual;
            final isCompleted = i < vm.pasoActual;
            final isPending = i > vm.pasoActual;
            return _pasoRow(pasos[i], isActive, isCompleted, isPending,
                i < pasos.length - 1);
          }),
        ],
      ),
    );
  }

  Widget _pasoRow(String texto, bool isActive, bool isCompleted, bool isPending,
      bool showLine) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? Colors.green
                      : (isActive ? Colors.orange : Colors.grey[700]),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : (isActive
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white,
                              ))
                          : Icon(Icons.circle, size: 8, color: Colors.grey[500])),
                ),
              ),
              if (showLine)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? Colors.green : Colors.grey[800],
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              texto,
              style: TextStyle(
                color: isPending ? Colors.grey : Colors.white,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletado(TransmisionViewModel vm) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 72, color: Colors.green),
            const SizedBox(height: 16),
            const Text('¡Solicitud Enviada!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            if (vm.numeroExpediente != null) ...[
              Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Expediente', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(vm.numeroExpediente!,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (vm.tiempoEstimado != null)
              Text('Tiempo estimado de respuesta: ${vm.tiempoEstimado}',
                  style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('FINALIZAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
