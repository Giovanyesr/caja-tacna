import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../ui/components/ct_widgets.dart';

class DecisionComiteScreen extends StatefulWidget {
  final String solicitudId;
  final String clienteNombre;
  final double montoSolicitado;
  final int plazoMeses;
  const DecisionComiteScreen({
    super.key, required this.solicitudId, required this.clienteNombre,
    required this.montoSolicitado, required this.plazoMeses,
  });
  @override
  State<DecisionComiteScreen> createState() => _DecisionComiteScreenState();
}

class _DecisionComiteScreenState extends State<DecisionComiteScreen> {
  String? _decision;
  final _montoCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _montoCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (_decision == null) return;
    setState(() => _enviando = true);
    try {
      final api = context.read<SupabaseService>();
      final result = await api.registrarDecisionComite(
        widget.solicitudId, _decision!,
        montoAprobado: double.tryParse(_montoCtrl.text),
        observaciones: _obsCtrl.text.isEmpty ? null : _obsCtrl.text,
      );
      if (!mounted) return;
      if (result['exito'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Solicitud ${_decision == 'rechazado' ? 'rechazada' : 'aprobada'}'),
          backgroundColor: _decision == 'rechazado' ? Colors.red : Colors.green,
        ));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['mensaje'] ?? 'Error'), backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Decisión del Comité')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        CtCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const CtSectionHeader(title: 'Resumen'),
          CtInfoRow(label: 'Cliente', value: widget.clienteNombre),
          CtInfoRow(label: 'Monto solicitado', value: 'S/ ${widget.montoSolicitado.toStringAsFixed(2)}'),
          CtInfoRow(label: 'Plazo', value: '${widget.plazoMeses} meses'),
        ])),
        const SizedBox(height: 16),
        const Text('Decisión', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        ...['aprobado', 'condicionado', 'rechazado'].map((d) {
          final sel = _decision == d;
          final labels = {'aprobado': 'Aprobado', 'condicionado': 'Condicionado', 'rechazado': 'Rechazado'};
          final colors = {'aprobado': Colors.green, 'condicionado': Colors.orange, 'rechazado': Colors.red};
          return Card(
            color: sel ? colors[d]!.withAlpha(20) : null,
            child: ListTile(
              leading: Icon(sel ? Icons.check_circle : Icons.circle_outlined, color: colors[d]),
              title: Text(labels[d]!, style: TextStyle(color: colors[d], fontWeight: sel ? FontWeight.bold : null)),
              subtitle: d == 'condicionado' ? const Text('Aprobar con monto reducido') : null,
              onTap: () => setState(() {
                _decision = d;
                if (d != 'condicionado') _montoCtrl.clear();
              }),
            ),
          );
        }),
        if (_decision == 'condicionado') Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: TextField(
            controller: _montoCtrl,
            decoration: const InputDecoration(labelText: 'Monto aprobado (S/)', prefixText: 'S/ '),
            keyboardType: TextInputType.number,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _obsCtrl,
          decoration: const InputDecoration(labelText: 'Observaciones del comité (opcional)'),
          maxLines: 3,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 48,
          child: ElevatedButton.icon(
            icon: _enviando
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.gavel),
            label: Text(_enviando ? 'Registrando...' : 'Registrar Decisión'),
            onPressed: (_decision == null || _enviando) ? null : _confirmar,
            style: ElevatedButton.styleFrom(
              backgroundColor: _decision == 'rechazado' ? Colors.red : Colors.green,
            ),
          ),
        ),
      ]),
    );
  }
}
