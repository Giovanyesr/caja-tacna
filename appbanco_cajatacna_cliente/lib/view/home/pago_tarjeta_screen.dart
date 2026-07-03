import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../viewmodel/home_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class PagoTarjetaScreen extends StatefulWidget {
  final Map<String, dynamic> tarjeta;
  const PagoTarjetaScreen({super.key, required this.tarjeta});

  @override
  State<PagoTarjetaScreen> createState() => _PagoTarjetaScreenState();
}

class _PagoTarjetaScreenState extends State<PagoTarjetaScreen> {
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
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pagar() async {
    final monto = double.tryParse(_montoCtrl.text);
    if (monto == null || monto <= 0) {
      setState(() => _error = 'Monto inválido');
      return;
    }
    setState(() { _enviando = true; _error = null; });
    try {
      final result = await context.read<SupabaseService>().pagarTarjetaCredito(
        widget.tarjeta['id'] as String? ?? '',
        _cuentaOrigenId, monto,
      );
      if (result['success'] == true && mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pago exitoso'), backgroundColor: Colors.green));
      } else if (mounted) {
        setState(() { _error = result['error'] as String? ?? 'Error'; _enviando = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _error = 'Error de conexión'; _enviando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tarjeta;
    final deuda = (t['saldo_deuda'] as num?)?.toDouble() ?? 0;
    final cuentas = context.watch<HomeViewModel>().cuentas;

    return Scaffold(
      appBar: AppBar(title: const Text('Pagar Tarjeta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('**** ${(t['numero_tarjeta'] as String? ?? '').substring(12)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Deuda actual: S/ ${deuda.toStringAsFixed(2)}',
                        style: const TextStyle(color: AppColors.primaryRed, fontSize: 16)),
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
              controller: _montoCtrl,
              decoration: const InputDecoration(labelText: 'Monto a pagar S/'),
              keyboardType: TextInputType.number,
            ),
            if (deuda > 0) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(label: Text('Mínimo S/ ${(deuda * 0.1).toStringAsFixed(2)}'), onPressed: () => _montoCtrl.text = (deuda * 0.1).toStringAsFixed(2)),
                  ActionChip(label: Text('Total S/ ${deuda.toStringAsFixed(2)}'), onPressed: () => _montoCtrl.text = deuda.toStringAsFixed(2)),
                ],
              ),
            ],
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
