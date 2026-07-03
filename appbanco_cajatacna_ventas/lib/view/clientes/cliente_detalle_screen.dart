import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/cliente_viewmodel.dart';

class ClienteDetalleScreen extends StatefulWidget {
  final String clienteId;
  const ClienteDetalleScreen({super.key, required this.clienteId});

  @override
  State<ClienteDetalleScreen> createState() => _ClienteDetalleScreenState();
}

class _ClienteDetalleScreenState extends State<ClienteDetalleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClienteViewModel>().loadCliente(widget.clienteId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClienteViewModel>();
    final c = vm.clienteDetalle;

    return Scaffold(
      appBar: AppBar(title: Text(c?['nombre_completo'] ?? 'Detalle')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : c == null
              ? const Center(child: Text('Cliente no encontrado'))
              : _buildContent(c),
    );
  }

  Widget _buildContent(Map<String, dynamic> c) {
    final score = c['score']?.toString();
    final segmento = c['segmento']?.toString();
    final montoMax = c['monto_max_sugerido']?.toString();
    final totalFichas = c['total_fichas']?.toString() ?? '0';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _section('Datos Personales'),
        _item('Nombre', c['nombre_completo'] ?? ''),
        _item('Email', c['email'] ?? ''),
        _item('DNI', c['dni'] ?? 'N/A'),
        _item('Estado', c['estado_cliente'] ?? 'prospecto'),
        const SizedBox(height: 16),
        _section('Negocio'),
        _item('Tipo', c['tipo_negocio'] ?? 'N/A'),
        _item('Zona', c['zona_negocio'] ?? 'N/A'),
        const SizedBox(height: 16),
        _section('Información Financiera'),
        _item('Ingreso mensual', _fmt(c['ingreso_mensual_est'])),
        _item('Gasto mensual', _fmt(c['gasto_mensual_est'])),
        _item('Deuda actual', _fmt(c['deuda_actual'])),
        const SizedBox(height: 16),
        _section('Scoring'),
        if (score != null && score != 'null') ...[
          _item('Score', score),
          _item('Segmento', segmento ?? ''),
          _item('Monto máximo', 'S/ ${double.tryParse(montoMax ?? '0')?.toStringAsFixed(0) ?? "0"}'),
        ] else
          const Text('Sin scoring disponible', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        _section('Actividad'),
        _item('Fichas de campo', totalFichas),
        _item('Rutas planificadas', c['total_rutas']?.toString() ?? '0'),
      ],
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.orange)),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 8),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  String _fmt(dynamic val) {
    final v = double.tryParse(val?.toString() ?? '');
    return v != null ? 'S/ ${v.toStringAsFixed(2)}' : 'N/A';
  }
}
