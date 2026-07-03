import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/buro_viewmodel.dart';
import '../../model/consulta_buro.dart';

class BuroConsultaScreen extends StatefulWidget {
  final String? documentoInicial;
  final String? nombreInicial;
  const BuroConsultaScreen({super.key, this.documentoInicial, this.nombreInicial});

  @override
  State<BuroConsultaScreen> createState() => _BuroConsultaScreenState();
}

class _BuroConsultaScreenState extends State<BuroConsultaScreen> {
  final _docCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _mostrarConsentimiento = false;

  @override
  void initState() {
    super.initState();
    if (widget.documentoInicial != null) _docCtrl.text = widget.documentoInicial!;
    if (widget.nombreInicial != null) _nombreCtrl.text = widget.nombreInicial!;
  }

  @override
  void dispose() {
    _docCtrl.dispose();
    _nombreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BuroViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Consulta Buró')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (vm.ultimaConsulta != null)
            _buildResultado(vm.ultimaConsulta!)
          else if (_mostrarConsentimiento)
            _buildConsentimiento(vm)
          else
            _buildFormulario(vm),
        ],
      ),
    );
  }

  Widget _buildFormulario(BuroViewModel vm) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Datos del cliente', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _docCtrl,
            decoration: const InputDecoration(labelText: 'N° Documento *'),
            maxLength: 8,
            keyboardType: TextInputType.number,
            validator: (v) => (v == null || v.length < 8) ? '8 dígitos' : null,
          ),
          TextFormField(
            controller: _nombreCtrl,
            decoration: const InputDecoration(labelText: 'Nombre del cliente'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('CONSULTAR HISTORIAL'),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _verificarReciente(vm);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _verificarReciente(BuroViewModel vm) async {
    final existente = await vm.buscarConsultaReciente(_docCtrl.text);
    if (!mounted) return;
    if (existente != null) {
      final usar = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Consulta reciente'),
          content: Text('Ya existe una consulta del ${existente.createdAt.substring(0, 10)}. ¿Deseas reutilizarla?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Nueva consulta')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reutilizar')),
          ],
        ),
      );
      if (usar == true && mounted) {
        return;
      }
    }
    setState(() => _mostrarConsentimiento = true);
  }

  Widget _buildConsentimiento(BuroViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Consentimiento Informado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Card(
          color: Colors.grey[900],
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'AUTORIZACIÓN PARA CONSULTA DE HISTORIAL CREDITICIO\n\n'
              'De conformidad con la Ley de Protección de Datos Personales (Ley 29733), '
              'autorizo a CAJA TACNA a consultar mi historial crediticio en las centrales de '
              'riesgo del sistema financiero, con la finalidad de evaluar mi solicitud de crédito.\n\n'
              'Declaro haber sido informado sobre el tratamiento de mis datos personales '
              'y el uso exclusivo de esta información para fines de evaluación crediticia.',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[700]!),
          ),
          child: GestureDetector(
            onTap: () => vm.firmarConsentimiento(),
            child: Center(
              child: vm.consentimientoFirmado
                  ? const Text('✓ Firmado', style: TextStyle(color: Colors.green, fontSize: 18))
                  : const Text('Tap para firmar', style: TextStyle(color: Colors.black38)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: vm.isLoading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.verified_user),
            label: Text(vm.isLoading ? 'Consultando...' : 'EJECUTAR CONSULTA'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: vm.isLoading
                ? null
                : () => vm.consultar(_docCtrl.text, _nombreCtrl.text),
          ),
        ),
      ],
    );
  }

  Widget _buildResultado(ConsultaBuro consulta) {
    final esRojo = consulta.semaforo == 'rojo';
    final esVerde = consulta.semaforo == 'verde';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: esRojo ? Colors.red.withAlpha(30) : (esVerde ? Colors.green.withAlpha(30) : Colors.amber.withAlpha(30)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  esRojo ? Icons.cancel : (esVerde ? Icons.check_circle : Icons.warning),
                  size: 48,
                  color: esRojo ? Colors.red : (esVerde ? Colors.green : Colors.amber),
                ),
                const SizedBox(height: 8),
                if (consulta.calificacionSbs != null)
                  Text('SBS: ${consulta.calificacionSbs}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                if (consulta.enListaNegra) ...[
                  const Text('BLOQUEADO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red)),
                  Text(consulta.motivoBloqueo ?? '', style: const TextStyle(color: Colors.redAccent)),
                ],
                const Divider(),
                _resRow('Entidades con deuda', '${consulta.entidadesDeuda}'),
                _resRow('Deuda total', 'S/ ${consulta.deudaTotal.toStringAsFixed(0)}'),
                _resRow('Mayor deuda', 'S/ ${consulta.mayorDeuda.toStringAsFixed(0)}'),
                _resRow('Mora máxima', '${consulta.diasMayorMora} días'),
              ],
            ),
          ),
        ),
        if (consulta.interpretacion != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Interpretación', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                  const SizedBox(height: 8),
                  Text(consulta.interpretacion!, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                ],
              ),
            ),
          ),
        ],
        if (!esRojo) ...[
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.arrow_forward),
              label: const Text('CONTINUAR CON SOLICITUD'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () => Navigator.pop(context, true),
            ),
          ),
        ],
        if (esRojo) ...[
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.block),
              label: const Text('ENTENDIDO'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, false),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () {
              context.read<BuroViewModel>().reset();
              setState(() => _mostrarConsentimiento = false);
            },
            child: const Text('Nueva consulta'),
          ),
        ),
      ],
    );
  }

  Widget _resRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
