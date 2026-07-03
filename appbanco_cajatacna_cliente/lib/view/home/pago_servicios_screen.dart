import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../viewmodel/home_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class PagoServiciosScreen extends StatefulWidget {
  const PagoServiciosScreen({super.key});

  @override
  State<PagoServiciosScreen> createState() => _PagoServiciosScreenState();
}

class _PagoServiciosScreenState extends State<PagoServiciosScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pago de Servicios')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: context.read<SupabaseService>().getServiciosDisponibles(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final servicios = snap.data ?? [];
          if (servicios.isEmpty) {
            return const Center(child: Text('No hay servicios disponibles'));
          }
          return RefreshIndicator(
            onRefresh: () async {},
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: servicios.length,
              itemBuilder: (_, i) {
                final s = servicios[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.accentBlue.withAlpha(26),
                      child: Icon(_iconoPorTipo(s['tipo'] as String? ?? ''), color: AppColors.accentBlue),
                    ),
                    title: Text(s['nombre'] as String? ?? ''),
                    subtitle: Text(s['tipo'] as String? ?? ''),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => _NuevoPagoScreen(servicio: s),
                    )),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  IconData _iconoPorTipo(String tipo) {
    switch (tipo) {
      case 'luz': return Icons.lightbulb;
      case 'agua': return Icons.water_drop;
      case 'telefono': return Icons.phone;
      case 'internet': return Icons.wifi;
      case 'tv_cable': return Icons.tv;
      case 'seguro': return Icons.shield;
      case 'impuesto': return Icons.receipt;
      default: return Icons.more_horiz;
    }
  }
}

class _NuevoPagoScreen extends StatefulWidget {
  final Map<String, dynamic> servicio;
  const _NuevoPagoScreen({required this.servicio});

  @override
  State<_NuevoPagoScreen> createState() => _NuevoPagoScreenState();
}

class _NuevoPagoScreenState extends State<_NuevoPagoScreen> {
  final _codigoCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  String _cuentaOrigenId = '';
  bool _enviando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final cuentas = context.read<HomeViewModel>().cuentas;
    if (cuentas.isNotEmpty) _cuentaOrigenId = cuentas[0]['id'] as String? ?? '';
  }

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pagar() async {
    if (_cuentaOrigenId.isEmpty || _codigoCtrl.text.isEmpty || _montoCtrl.text.isEmpty) {
      setState(() => _error = 'Completa todos los campos');
      return;
    }
    final monto = double.tryParse(_montoCtrl.text);
    if (monto == null || monto <= 0) {
      setState(() => _error = 'Monto inválido');
      return;
    }
    setState(() { _enviando = true; _error = null; });
    try {
      final result = await context.read<SupabaseService>().pagarServicio(
        widget.servicio['id'] as String? ?? '',
        _codigoCtrl.text, monto, _cuentaOrigenId,
      );
      if (result['success'] == true && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pago exitoso'), backgroundColor: Colors.green));
      } else if (mounted) {
        setState(() { _error = result['error'] as String? ?? 'Error al pagar'; _enviando = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _error = 'Error de conexión'; _enviando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuentas = context.watch<HomeViewModel>().cuentas;
    return Scaffold(
      appBar: AppBar(title: Text(widget.servicio['nombre'] as String? ?? 'Pago')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info, color: AppColors.accentBlue),
                    const SizedBox(width: 12),
                    Expanded(child: Text('${widget.servicio['nombre']} • ${widget.servicio['tipo']}')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: cuentas.any((c) => c['id'] == _cuentaOrigenId) ? _cuentaOrigenId : null,
              decoration: const InputDecoration(labelText: 'Cuenta de cargo'),
              items: cuentas.map((c) => DropdownMenuItem(
                value: c['id'] as String? ?? '',
                child: Text('${c['numero_cuenta']} - S/ ${(c['saldo'] as num?)?.toStringAsFixed(2) ?? '0'}'),
              )).toList(),
              onChanged: (v) => setState(() => _cuentaOrigenId = v ?? ''),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codigoCtrl,
              decoration: const InputDecoration(labelText: 'Código de suministro / contrato'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montoCtrl,
              decoration: const InputDecoration(labelText: 'Monto a pagar S/'),
              keyboardType: TextInputType.number,
            ),
            if (_error != null) Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_error!, style: const TextStyle(color: AppColors.primaryRed)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _enviando ? null : _pagar,
                child: _enviando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pagar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
