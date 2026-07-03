import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../ui/components/ct_widgets.dart';

class DesembolsoScreen extends StatefulWidget {
  final String solicitudId;
  final String clienteNombre;
  final double montoAprobado;
  final int plazoMeses;
  final double cuotaEstimada;
  const DesembolsoScreen({
    super.key, required this.solicitudId, required this.clienteNombre,
    required this.montoAprobado, required this.plazoMeses, required this.cuotaEstimada,
  });
  @override
  State<DesembolsoScreen> createState() => _DesembolsoScreenState();
}

class _DesembolsoScreenState extends State<DesembolsoScreen> {
  final _montoCtrl = TextEditingController();
  DateTime _fechaDesembolso = DateTime.now();
  int _diaPago = 3;
  bool _enviando = false;
  List<Map<String, dynamic>>? _cronograma;

  @override
  void initState() {
    super.initState();
    _montoCtrl.text = widget.montoAprobado.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _desembolsar() async {
    final monto = double.tryParse(_montoCtrl.text);
    if (monto == null || monto <= 0) return;
    setState(() => _enviando = true);
    try {
      final api = context.read<SupabaseService>();
      final result = await api.registrarDesembolso(
        widget.solicitudId, monto,
        _fechaDesembolso.toIso8601String().split('T')[0],
        _diaPago,
      );
      if (!mounted) return;
      if (result['exito'] == true) {
        setState(() => _cronograma = (result['cronograma'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map)).toList());
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Desembolso registrado exitosamente'),
          backgroundColor: Colors.green,
        ));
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
      appBar: AppBar(title: const Text('Desembolso')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        CtCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const CtSectionHeader(title: 'Datos del Desembolso'),
          CtInfoRow(label: 'Cliente', value: widget.clienteNombre),
          CtInfoRow(label: 'Plazo', value: '${widget.plazoMeses} meses'),
        ])),
        const SizedBox(height: 12),
        TextField(
          controller: _montoCtrl,
          decoration: const InputDecoration(labelText: 'Monto a desembolsar (S/)', prefixText: 'S/ '),
          keyboardType: TextInputType.number,
          enabled: _cronograma == null,
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Fecha de desembolso'),
          subtitle: Text('${_fechaDesembolso.day}/${_fechaDesembolso.month}/${_fechaDesembolso.year}'),
          trailing: const Icon(Icons.calendar_today),
          onTap: _cronograma == null ? () async {
            final date = await showDatePicker(
              context: context, initialDate: _fechaDesembolso,
              firstDate: DateTime(2025), lastDate: DateTime(2030),
            );
            if (date != null) setState(() => _fechaDesembolso = date);
          } : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'Día de pago'),
          initialValue: _diaPago,
          items: [1, 2, 3, 5, 10, 15, 20, 25, 28].map((d) =>
            DropdownMenuItem(value: d, child: Text('Día $d de cada mes')),
          ).toList(),
          onChanged: _cronograma == null ? (v) => setState(() => _diaPago = v!) : null,
        ),
        const SizedBox(height: 24),
        if (_cronograma == null)
          SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton.icon(
              icon: _enviando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.account_balance),
              label: Text(_enviando ? 'Procesando...' : 'Registrar Desembolso'),
              onPressed: _enviando ? null : _desembolsar,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ),
        if (_cronograma != null) ...[
          const Text('Cronograma de Pagos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...List.generate(_cronograma!.length, (i) {
            final c = _cronograma![i];
            return Card(
              margin: const EdgeInsets.only(bottom: 4),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  CircleAvatar(
                    radius: 14,
                    child: Text('${c['cuota_nro']}', style: const TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Vence: ${c['fecha_pago']}', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                      Text('Capital: S/ ${(c['capital'] as num).toStringAsFixed(2)} | Interés: S/ ${(c['interes'] as num).toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ]),
                  ),
                  Text('S/ ${(c['monto_cuota'] as num).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                ]),
              ),
            );
          }),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: const Text('Finalizar'),
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
            ),
          ),
        ],
      ]),
    );
  }
}
