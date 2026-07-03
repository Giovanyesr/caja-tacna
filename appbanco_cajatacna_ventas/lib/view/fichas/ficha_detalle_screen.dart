import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/ficha_viewmodel.dart';
import '../../model/ficha_campo.dart';

class FichaDetalleScreen extends StatefulWidget {
  final String fichaId;
  const FichaDetalleScreen({super.key, required this.fichaId});

  @override
  State<FichaDetalleScreen> createState() => _FichaDetalleScreenState();
}

class _FichaDetalleScreenState extends State<FichaDetalleScreen> {
  final _montoCtrl = TextEditingController(text: '5000');
  int _plazo = 12;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FichaViewModel>().loadFicha(widget.fichaId);
    });
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FichaViewModel>();
    final ficha = vm.fichaActual;

    return Scaffold(
      appBar: AppBar(title: Text(ficha?.nombreCliente ?? 'Detalle')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ficha == null
              ? const Center(child: Text('Ficha no encontrada'))
              : _buildContent(vm, ficha),
    );
  }

  Widget _buildContent(FichaViewModel vm, FichaCampo ficha) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card('Datos del Cliente', [
          _infoTile('Cliente', ficha.nombreCliente),
          _infoTile('Tipo visita', ficha.tipoVisitaLabel),
          _infoTile('Estado', ficha.estadoLabel),
          if (ficha.tipoCliente != null) _infoTile('Tipo cliente', ficha.tipoCliente!),
          if (ficha.distrito != null) _infoTile('Distrito', ficha.distrito!),
          if (ficha.direccion != null) _infoTile('Dirección', ficha.direccion!),
          if (ficha.referencia != null) _infoTile('Referencia', ficha.referencia!),
        ]),
        const SizedBox(height: 12),

        _card('Datos del Negocio', [
          if (ficha.negocioNombre != null) _infoTile('Negocio', ficha.negocioNombre!),
          if (ficha.negocioRubro != null) _infoTile('Rubro', ficha.negocioRubro!),
        ]),
        const SizedBox(height: 12),

        _card('Información Financiera', [
          _infoTile('Ingreso declarado', 'S/ ${ficha.ingresoDeclarado.toStringAsFixed(2)}'),
          _infoTile('Gasto declarado', 'S/ ${ficha.gastoDeclarado.toStringAsFixed(2)}'),
          if (ficha.patrimonio > 0) _infoTile('Patrimonio', 'S/ ${ficha.patrimonio.toStringAsFixed(2)}'),
          if (ficha.activos > 0) _infoTile('Activos', 'S/ ${ficha.activos.toStringAsFixed(2)}'),
          if (ficha.pasivos > 0) _infoTile('Pasivos', 'S/ ${ficha.pasivos.toStringAsFixed(2)}'),
          _infoTile('Monto solicitado', 'S/ ${ficha.montoSolicitado.toStringAsFixed(2)}'),
          if (ficha.scoreObtenido > 0)
            _infoTile('Score', '${ficha.scoreObtenido.toStringAsFixed(1)} (${ficha.scoreLabel})'),
          if (ficha.observaciones != null && ficha.observaciones!.isNotEmpty)
            _infoTile('Observaciones', ficha.observaciones!),
          if (ficha.creadaOffline) _infoTile('Modo', 'Offline no sincronizado'),
        ]),
        const SizedBox(height: 12),

        if (ficha.scoreObtenido > 0 && ficha.montoMaxSugerido != null && ficha.montoMaxSugerido! > 0)
          _preaprobadoCard(ficha),
        if (ficha.clienteUserId != null) ...[
          const SizedBox(height: 12),
          _buildPaymentChart(),
          const SizedBox(height: 12),
          _buildEvaluacionCredito(vm, ficha),
        ],
        if (ficha.latitud != null && ficha.longitud != null) ...[
          const SizedBox(height: 12),
          _card('Ubicación GPS', [
            _infoTile('Latitud', ficha.latitud!.toStringAsFixed(6)),
            _infoTile('Longitud', ficha.longitud!.toStringAsFixed(6)),
          ]),
        ],
      ],
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _preaprobadoCard(FichaCampo ficha) {
    return Card(
      color: Colors.green.withAlpha(20),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                const Text('Oferta Pre-aprobada', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
            const Divider(color: Colors.green),
            _infoTile('Monto máximo', 'S/ ${ficha.montoMaxSugerido!.toStringAsFixed(0)}'),
            _infoTile('Segmento', ficha.segmento ?? '--'),
            _infoTile('Recomendación', ficha.recomendacion ?? '--'),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Comportamiento de Pagos', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
            const Divider(),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 5000,
                  barGroups: _mockBarras(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final meses = ['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'];
                          return Text(meses[v.toInt() % 12], style: const TextStyle(fontSize: 9));
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _leyenda(Colors.green, 'Puntual'),
                _leyenda(Colors.red, 'Con mora'),
                _leyenda(Colors.grey, 'Sin cuota'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _mockBarras() {
    return List.generate(6, (i) {
      final colores = [Colors.green, Colors.green, Colors.red, Colors.green, Colors.grey, Colors.green];
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: 3000 + (i * 200),
            color: colores[i],
            width: 18,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });
  }

  Widget _leyenda(Color color, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildEvaluacionCredito(FichaViewModel vm, FichaCampo ficha) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Evaluación de Crédito', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (vm.evaluacion != null) ...[
              Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _resultRow('Score', '${vm.evaluacion!['score']}'),
                      _resultRow('Segmento', '${vm.evaluacion!['segmento']}'),
                      _resultRow('Decisión', '${vm.evaluacion!['decision']}'),
                      _resultRow('Cuota mensual', 'S/ ${vm.evaluacion!['cuota_mensual']}'),
                      _resultRow('Monto máx.', 'S/ ${vm.evaluacion!['monto_max_aprobable']}'),
                      const SizedBox(height: 8),
                      Text(
                        '${vm.evaluacion!['mensaje']}',
                        style: TextStyle(
                          color: (vm.evaluacion!['aprobacion_inmediata'] == true)
                              ? Colors.green
                              : Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _montoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Monto S/', border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _plazo,
                      decoration: const InputDecoration(
                        labelText: 'Plazo', border: OutlineInputBorder(),
                      ),
                      items: [6, 12, 18, 24, 36]
                          .map((p) => DropdownMenuItem(value: p, child: Text('$p meses')))
                          .toList(),
                      onChanged: (v) => setState(() => _plazo = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: vm.isLoading ? null : () => _evaluar(vm, ficha.id),
                child: vm.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('EVALUAR CRÉDITO'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _evaluar(FichaViewModel vm, String fichaId) async {
    final monto = double.tryParse(_montoCtrl.text) ?? 5000;
    await vm.evaluarCredito(fichaId, monto, _plazo);
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
