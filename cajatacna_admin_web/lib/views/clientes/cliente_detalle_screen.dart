import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../widgets/status_badge.dart';

class ClienteDetalleScreen extends StatefulWidget {
  final String dni;
  const ClienteDetalleScreen({super.key, required this.dni});

  @override
  State<ClienteDetalleScreen> createState() => _ClienteDetalleScreenState();
}

class _ClienteDetalleScreenState extends State<ClienteDetalleScreen> {
  Map<String, dynamic>? _cliente;
  List<Map<String, dynamic>> _solicitudes = [];
  List<Map<String, dynamic>> _historialBuro = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<SupabaseService>();
      final vm = context.read<ClientesViewModel>();
      _cliente = await vm.getDetalle(widget.dni);
      _solicitudes = await vm.getSolicitudes(widget.dni);
      _historialBuro = await api.getClienteHistorial(widget.dni);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Cliente')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cliente == null
              ? const Center(child: Text('Cliente no encontrado'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        CircleAvatar(radius: 32, child: Text((_cliente!['nombres']?.toString() ?? '?')[0], style: const TextStyle(fontSize: 28))),
                        const SizedBox(width: 16),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${_cliente!['nombres'] ?? ''} ${_cliente!['apellidos'] ?? ''}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('DNI: ${_cliente!['dni'] ?? ''}', style: const TextStyle(color: Colors.grey)),
                          ],
                        )),
                        StatusBadge(status: _cliente!['estado_cliente']?.toString() ?? ''),
                      ]),
                      const SizedBox(height: 24),
                      _buildInfoCard(),
                      const SizedBox(height: 16),
                      _buildBuroCard(),
                      const SizedBox(height: 16),
                      _buildCreditosCard(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard() {
    final cuentas = _cliente!['cuentas_ahorro'] as List? ?? [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Información', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            _field('Tipo Negocio', _cliente!['tipo_negocio']?.toString()),
            _field('Zona', _cliente!['zona_negocio']?.toString()),
            _field('Ingreso Mensual', 'S/ ${(_cliente!['ingreso_mensual_est'] as num?)?.toStringAsFixed(2) ?? '0'}'),
            _field('Deuda Actual', 'S/ ${(_cliente!['deuda_actual'] as num?)?.toStringAsFixed(2) ?? '0'}'),
            _field('Puntaje Crediticio', _cliente!['puntaje_crediticio']?.toString()),
            if (cuentas.isNotEmpty) ...[
              _field('Nro Cuenta', cuentas.first['numero_cuenta']?.toString()),
              _field('Saldo Cuenta', 'S/ ${(cuentas.first['saldo'] as num?)?.toStringAsFixed(2) ?? '0'}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBuroCard() {
    if (_historialBuro.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Historial de Buró', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ..._historialBuro.map((b) => ListTile(
              dense: true,
              title: Text('Calificación: ${b['calificacion'] ?? '-'}', style: const TextStyle(fontSize: 13)),
              subtitle: Text('Deuda: S/ ${(b['deuda_total'] as num?)?.toStringAsFixed(2) ?? '0'} | Entidades: ${b['entidades_deuda'] ?? 0} | Mora: ${b['dias_mayor_mora'] ?? 0} días', style: const TextStyle(fontSize: 11)),
              trailing: Text(b['created_at']?.toString().substring(0, 10) ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditosCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Solicitudes de Crédito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text('${_solicitudes.length} registros', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
            const Divider(),
            if (_solicitudes.isEmpty)
              const Text('Sin solicitudes registradas', style: TextStyle(color: Colors.grey))
            else
              ..._solicitudes.map((s) => ListTile(
                dense: true,
                title: Text('S/ ${(s['monto_solicitado'] as num?)?.toStringAsFixed(2) ?? '0'}', style: const TextStyle(fontSize: 13)),
                subtitle: Text(s['numero_expediente']?.toString() ?? '', style: const TextStyle(fontSize: 11)),
                trailing: StatusBadge(status: s['estado']?.toString() ?? '', fontSize: 10),
              )),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value ?? '-', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
      ]),
    );
  }
}
