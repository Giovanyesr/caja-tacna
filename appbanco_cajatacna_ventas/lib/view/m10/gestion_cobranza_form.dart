import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/cartera_vencida.dart';
import '../../viewmodel/cobranza_viewmodel.dart';

class GestionCobranzaFormScreen extends StatefulWidget {
  final CarteraVencida cartera;
  const GestionCobranzaFormScreen({super.key, required this.cartera});
  @override
  State<GestionCobranzaFormScreen> createState() => _GestionCobranzaFormScreenState();
}

class _GestionCobranzaFormScreenState extends State<GestionCobranzaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String _tipoGestion = 'llamada';
  String _resultado = 'sin_contacto';
  final _montoPagadoCtrl = TextEditingController();
  final _montoComprometidoCtrl = TextEditingController();
  final _observacionesCtrl = TextEditingController();
  DateTime? _fechaCompromiso;
  bool _isLoading = false;

  @override
  void dispose() {
    _montoPagadoCtrl.dispose();
    _montoComprometidoCtrl.dispose();
    _observacionesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.cartera;

    return Scaffold(
      appBar: AppBar(title: Text('Gestión: ${s.nombreCliente}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(color: Colors.grey[850], child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.nombreCliente, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('${s.documento ?? ''} · S/ ${s.saldoVencido.toStringAsFixed(0)} vencido · ${s.diasMora} días mora',
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            )),
            const SizedBox(height: 16),
            const Text('Tipo de Gestión', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'visita', label: Text('Visita'), icon: Icon(Icons.person_pin)),
                ButtonSegment(value: 'llamada', label: Text('Llamada'), icon: Icon(Icons.phone)),
                ButtonSegment(value: 'mensaje', label: Text('Mensaje'), icon: Icon(Icons.message)),
              ],
              selected: {_tipoGestion},
              onSelectionChanged: (v) => setState(() => _tipoGestion = v.first),
            ),
            const SizedBox(height: 16),
            const Text('Resultado', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _resultado,
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.all(12)),
              items: const [
                DropdownMenuItem(value: 'sin_contacto', child: Text('Sin contacto')),
                DropdownMenuItem(value: 'compromiso_pago', child: Text('Compromiso de pago')),
                DropdownMenuItem(value: 'pago_parcial', child: Text('Pago parcial')),
                DropdownMenuItem(value: 'se_niega_pagar', child: Text('Se niega a pagar')),
              ],
              onChanged: (v) => setState(() => _resultado = v ?? 'sin_contacto'),
            ),
            const SizedBox(height: 12),
            if (_resultado == 'pago_parcial')
              TextFormField(
                controller: _montoPagadoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto pagado (S/)',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            if (_resultado == 'compromiso_pago') ...[
              TextFormField(
                controller: _montoComprometidoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto comprometido (S/)',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_fechaCompromiso != null
                    ? 'Compromiso: ${_fechaCompromiso!.day}/${_fechaCompromiso!.month}/${_fechaCompromiso!.year}'
                    : 'Seleccionar fecha de compromiso'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (picked != null) setState(() => _fechaCompromiso = picked);
                },
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _observacionesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: _isLoading
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_isLoading ? 'Guardando...' : 'Registrar Gestión'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.all(14)),
                onPressed: _isLoading ? null : () => _guardar(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar(BuildContext ctx) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final vm = context.read<CobranzaViewModel>();
    final ok = await vm.registrarGestion(
      widget.cartera.id,
      _tipoGestion,
      _resultado,
      montoPagado: double.tryParse(_montoPagadoCtrl.text) ?? 0,
      fechaCompromiso: _fechaCompromiso?.toIso8601String(),
      montoComprometido: double.tryParse(_montoComprometidoCtrl.text) ?? 0,
      observaciones: _observacionesCtrl.text.isNotEmpty ? _observacionesCtrl.text : null,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gestión registrada')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vm.errorMessage ?? 'Error')));
    }
  }
}
