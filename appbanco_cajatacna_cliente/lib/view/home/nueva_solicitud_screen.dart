import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';

class NuevaSolicitudScreen extends StatefulWidget {
  const NuevaSolicitudScreen({super.key});
  @override
  State<NuevaSolicitudScreen> createState() => _NuevaSolicitudScreenState();
}

class _NuevaSolicitudScreenState extends State<NuevaSolicitudScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoCtrl = TextEditingController();
  final _destinoCtrl = TextEditingController();

  int _plazo = 12;
  String _garantia = 'sin_garantia';
  double _tea = 43.92;
  bool _conSeguro = false;
  bool _enviando = false;

  double get _cuotaEstimada {
    final tem = (pow(1 + _tea / 100, 1 / 12) as double) - 1;
    final monto = double.tryParse(_montoCtrl.text) ?? 0;
    if (monto <= 0 || _plazo <= 0 || tem <= 0) return 0;
    final factor = pow(1 + tem, _plazo) as double;
    return monto * (tem * factor) / (factor - 1);
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _destinoCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      final api = context.read<SupabaseService>();
      final monto = double.tryParse(_montoCtrl.text) ?? 0;
      final result = await api.crearSolicitud(
        monto: monto, plazo: _plazo, destino: _destinoCtrl.text,
        garantia: _garantia, tea: _tea,
      );
      if (!mounted) return;
      if (result['exito'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Solicitud creada: ${result['numero_expediente']}'),
          backgroundColor: Colors.green,
        ));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['mensaje'] ?? 'Error al crear solicitud'),
          backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'), backgroundColor: Colors.red,
        ));
      }
    }
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Solicitud')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Crédito Empresarial - Microempresa',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _montoCtrl,
            decoration: const InputDecoration(labelText: 'Monto solicitado (S/)', prefixText: 'S/ '),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Ingrese el monto';
              final m = double.tryParse(v);
              if (m == null || m < 100) return 'Monto mínimo S/100';
              return null;
            },
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          const Text('Plazo (meses)', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, children: [6, 12, 18, 24, 36].map((p) => ChoiceChip(
            label: Text('$p meses', style: const TextStyle(fontSize: 12)),
            selected: _plazo == p,
            onSelected: (_) => setState(() => _plazo = p),
          )).toList()),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Garantía'),
            initialValue: _garantia,
            items: const [
              DropdownMenuItem(value: 'sin_garantia', child: Text('Sin garantía')),
              DropdownMenuItem(value: 'hipotecaria', child: Text('Hipotecaria')),
              DropdownMenuItem(value: 'prendaria', child: Text('Prendaria')),
              DropdownMenuItem(value: 'aval', child: Text('Aval')),
              DropdownMenuItem(value: 'vehicular', child: Text('Vehicular')),
            ],
            onChanged: (v) => setState(() => _garantia = v!),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _destinoCtrl,
            decoration: const InputDecoration(labelText: 'Destino del crédito'),
            maxLines: 2,
            validator: (v) => (v == null || v.isEmpty) ? 'Indique el destino' : null,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Con seguro de desgravamen'),
            subtitle: Text(_conSeguro ? 'TEA 40.92%' : 'TEA 43.92%'),
            value: _conSeguro,
            onChanged: (v) => setState(() {
              _conSeguro = v;
              _tea = v ? 40.92 : 43.92;
            }),
          ),
          const SizedBox(height: 16),
          if (_cuotaEstimada > 0) Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text('Cuota mensual estimada',
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
                Text('S/ ${_cuotaEstimada.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 8),
                Text('TEA: ${_tea.toStringAsFixed(2)}% | Plazo: $_plazo meses',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              icon: _enviando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: Text(_enviando ? 'Enviando...' : 'Enviar Solicitud'),
              onPressed: _enviando ? null : _enviar,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
            ),
          ),
        ]),
      ),
    );
  }
}
