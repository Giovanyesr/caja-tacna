import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/pre_evaluacion_viewmodel.dart';

class PreEvaluacionScreen extends StatefulWidget {
  const PreEvaluacionScreen({super.key});

  @override
  State<PreEvaluacionScreen> createState() => _PreEvaluacionScreenState();
}

class _PreEvaluacionScreenState extends State<PreEvaluacionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _docCtrl = TextEditingController();
  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _ingresoCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();

  String _tipoNegocio = 'comercio';
  String _destinoCredito = 'capital_trabajo';
  int _antiguedadAnos = 2;
  int _antiguedadMeses = 0;

  @override
  void dispose() {
    _docCtrl.dispose();
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _ingresoCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _preEvaluar() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<PreEvaluacionViewModel>();
    await vm.preEvaluar({
      'documento': _docCtrl.text,
      'nombres': _nombresCtrl.text,
      'apellidos': _apellidosCtrl.text,
      'tipo_negocio': _tipoNegocio,
      'antiguedad_anos': _antiguedadAnos,
      'antiguedad_meses': _antiguedadMeses,
      'ingreso_estimado': double.tryParse(_ingresoCtrl.text) ?? 0,
      'monto_solicitado': double.tryParse(_montoCtrl.text) ?? 0,
      'destino_credito': _destinoCredito,
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PreEvaluacionViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pre-evaluación')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (vm.resultado != null) _buildResultado(vm),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Datos del Prospecto', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _docCtrl,
                  decoration: const InputDecoration(labelText: 'N° Documento'),
                  maxLength: 8,
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.length < 8) ? '8 dígitos' : null,
                ),
                TextFormField(
                  controller: _nombresCtrl,
                  decoration: const InputDecoration(labelText: 'Nombres'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: _apellidosCtrl,
                  decoration: const InputDecoration(labelText: 'Apellidos'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _tipoNegocio,
                  decoration: const InputDecoration(labelText: 'Tipo de negocio'),
                  items: 'bodega,ferreteria,restaurante,transporte,agro,confecciones,comercio,taller,otro'
                      .split(',').map((r) => DropdownMenuItem(value: r, child: Text(r[0].toUpperCase() + r.substring(1))))
                      .toList(),
                  onChanged: (v) => setState(() => _tipoNegocio = v!),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(labelText: 'Antigüedad (años)'),
                        keyboardType: TextInputType.number,
                        initialValue: _antiguedadAnos.toString(),
                        onChanged: (v) => _antiguedadAnos = int.tryParse(v) ?? 0,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(labelText: 'Meses'),
                        keyboardType: TextInputType.number,
                        initialValue: _antiguedadMeses.toString(),
                        onChanged: (v) => _antiguedadMeses = int.tryParse(v) ?? 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _ingresoCtrl,
                  decoration: const InputDecoration(labelText: 'Ingresos mensuales', prefixText: 'S/ '),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _montoCtrl,
                  decoration: const InputDecoration(labelText: 'Monto solicitado', prefixText: 'S/ '),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _destinoCredito,
                  decoration: const InputDecoration(labelText: 'Destino del crédito'),
                  items: const [
                    DropdownMenuItem(value: 'capital_trabajo', child: Text('Capital de trabajo')),
                    DropdownMenuItem(value: 'activo_fijo', child: Text('Activo fijo')),
                    DropdownMenuItem(value: 'mejora_vivienda', child: Text('Mejora de vivienda')),
                    DropdownMenuItem(value: 'consumo', child: Text('Consumo')),
                    DropdownMenuItem(value: 'educacion', child: Text('Educación')),
                  ],
                  onChanged: (v) => setState(() => _destinoCredito = v!),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: vm.isLoading ? null : _preEvaluar,
                    child: vm.isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('PRE-EVALUAR'),
                  ),
                ),
                if (vm.resultado != null) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        vm.reset();
                        _formKey.currentState?.reset();
                      },
                      child: const Text('Nueva evaluación'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultado(PreEvaluacionViewModel vm) {
    Color color;
    IconData icono;
    switch (vm.resultado) {
      case 'APTO':
        color = Colors.green;
        icono = Icons.check_circle;
        break;
      case 'REVISAR':
        color = Colors.amber;
        icono = Icons.warning;
        break;
      default:
        color = Colors.red;
        icono = Icons.cancel;
    }

    return Card(
      color: color.withAlpha(25),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icono, size: 48, color: color),
            const SizedBox(height: 8),
            Text(vm.mensajeResultado ?? '', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            if (vm.puntaje != null) ...[
              const SizedBox(height: 4),
              Text('Puntaje interno: ${vm.puntaje!.toStringAsFixed(0)}/100', style: const TextStyle(color: Colors.white70)),
            ],
            const SizedBox(height: 12),
            if (vm.resultado == 'APTO')
              ElevatedButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Iniciar solicitud formal'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () => Navigator.pop(context),
              ),
          ],
        ),
      ),
    );
  }
}
