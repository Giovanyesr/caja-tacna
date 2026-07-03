import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  final _tipoCambioCompraCtrl = TextEditingController();
  final _tipoCambioVentaCtrl = TextEditingController();
  bool _loadingTc = true;
  bool _savingTc = false;

  @override
  void initState() {
    super.initState();
    _loadTipoCambio();
  }

  @override
  void dispose() {
    _tipoCambioCompraCtrl.dispose();
    _tipoCambioVentaCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTipoCambio() async {
    try {
      final api = context.read<SupabaseService>();
      final result = await api.client.from('tipos_cambio').select('tipo_compra, tipo_venta').limit(1).single();
      _tipoCambioCompraCtrl.text = '${result['tipo_compra']}';
      _tipoCambioVentaCtrl.text = '${result['tipo_venta']}';
    } catch (_) {}
    if (mounted) setState(() => _loadingTc = false);
  }

  Future<void> _saveTipoCambio() async {
    final compra = double.tryParse(_tipoCambioCompraCtrl.text);
    final venta = double.tryParse(_tipoCambioVentaCtrl.text);
    if (compra == null || venta == null) return;
    setState(() => _savingTc = true);
    try {
      final api = context.read<SupabaseService>();
      await api.client.from('tipos_cambio').update({'tipo_compra': compra, 'tipo_venta': venta}).eq('moneda_origen', 'USD');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tipo de cambio actualizado')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _savingTc = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tipo de Cambio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _loadingTc
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('USD → PEN', style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: TextField(
                                controller: _tipoCambioCompraCtrl,
                                decoration: const InputDecoration(labelText: 'Compra'),
                                keyboardType: TextInputType.number,
                              )),
                              const SizedBox(width: 16),
                              Expanded(child: TextField(
                                controller: _tipoCambioVentaCtrl,
                                decoration: const InputDecoration(labelText: 'Venta'),
                                keyboardType: TextInputType.number,
                              )),
                              const SizedBox(width: 16),
                              ElevatedButton(
                                onPressed: _savingTc ? null : _saveTipoCambio,
                                child: _savingTc
                                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Text('Guardar'),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
