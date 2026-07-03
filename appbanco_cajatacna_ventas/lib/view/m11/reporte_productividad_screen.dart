import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../viewmodel/supervision_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/components/ct_widgets.dart';

class ReporteProductividadScreen extends StatefulWidget {
  const ReporteProductividadScreen({super.key});
  @override
  State<ReporteProductividadScreen> createState() => _ReporteProductividadScreenState();
}

class _ReporteProductividadScreenState extends State<ReporteProductividadScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<SupervisionViewModel>().loadProductividad());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SupervisionViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Productividad del Mes'), actions: [
        IconButton(icon: const Icon(Icons.picture_as_pdf), tooltip: 'Exportar PDF',
            onPressed: vm.productividad.isEmpty ? null : () {}),
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => vm.loadProductividad()),
      ]),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => vm.loadProductividad(),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                _buildResumen(vm),
                const SizedBox(height: 12),
                _buildGrafico(vm),
                const SizedBox(height: 12),
                _buildTabla(vm),
              ]),
            ),
    );
  }

  Widget _buildResumen(SupervisionViewModel vm) {
    return CtCard(
      withGoldBorder: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CtSectionHeader(title: 'Resumen de Agencia'),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          CtStatIndicator(label: 'Asesores', value: '${vm.totalAsesores}', color: AppColors.info),
          CtStatIndicator(label: 'Enviadas', value: '${vm.totalEnviadas}', color: Colors.indigo),
          CtStatIndicator(label: 'Aprobadas', value: '${vm.totalAprobadas}', color: AppColors.success),
          CtStatIndicator(label: 'Desemb.', value: '${vm.totalDesembolsadas}', color: Colors.teal),
        ]),
        const Divider(),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          CtStatIndicator(label: 'Monto Total', value: 'S/ ${vm.montoTotalAgencia.toStringAsFixed(0)}', color: AppColors.primaryRed),
          CtStatIndicator(label: 'Tasa Aprob.', value: '${vm.tasaAprobacionGlobal.toStringAsFixed(1)}%', color: Colors.orange),
        ]),
        if (vm.mejorAsesor != null) Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(children: [
            const Icon(Icons.emoji_events, color: AppColors.primaryRed, size: 18),
            const SizedBox(width: 6),
            Text('Mejor: ${vm.mejorAsesor!.codigoAsesor} (${vm.mejorAsesor!.aprobadas} aprob.)',
                style: const TextStyle(color: AppColors.primaryRed, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildGrafico(SupervisionViewModel vm) {
    if (vm.productividad.isEmpty) return const SizedBox.shrink();
    return CtCard(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CtSectionHeader(title: 'Comparativo por Asesor'),
        SizedBox(
          height: 200,
          child: BarChart(BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: vm.productividad.fold(0.0, (s, p) => s > p.enviadas ? s : p.enviadas.toDouble()) + 2,
            barTouchData: BarTouchData(enabled: true, touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (g, i, rod, r) => BarTooltipItem('${rod.toY.toInt()}', const TextStyle(color: Colors.white)),
            )),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, m) {
                  final i = v.toInt();
                  if (i < 0 || i >= vm.productividad.length) return const SizedBox.shrink();
                  return SideTitleWidget(meta: m, child: Text(vm.productividad[i].codigoAsesor.length > 6
                      ? vm.productividad[i].codigoAsesor.substring(0, 6)
                      : vm.productividad[i].codigoAsesor,
                      style: const TextStyle(fontSize: 8, color: AppColors.textLight)));
                },
                reservedSize: 26,
              )),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 26,
                  getTitlesWidget: (v, m) => SideTitleWidget(meta: m, child: Text('${v.toInt()}',
                       style: const TextStyle(fontSize: 9, color: AppColors.textLight))))),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1,
                getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderLight, strokeWidth: 0.5)),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(vm.productividad.length, (i) => BarChartGroupData(x: i, barRods: [
              BarChartRodData(toY: vm.productividad[i].enviadas.toDouble(), color: Colors.indigo, width: 14, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
              BarChartRodData(toY: vm.productividad[i].aprobadas.toDouble(), color: AppColors.success, width: 14, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
              BarChartRodData(toY: vm.productividad[i].desembolsadas.toDouble(), color: Colors.teal, width: 14, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
            ])),
          )),
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _legend(Colors.indigo, 'Enviadas'),
          const SizedBox(width: 16),
          _legend(AppColors.success, 'Aprobadas'),
          const SizedBox(width: 16),
          _legend(Colors.teal, 'Desembolsadas'),
        ]),
      ],
    ));
  }

  Widget _legend(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
    ]);
  }

  Widget _buildTabla(SupervisionViewModel vm) {
    if (vm.productividad.isEmpty) return const CtEmptyState(message: 'Sin datos de productividad');
    return CtCard(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CtSectionHeader(title: 'Detalle por Asesor'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.surfaceCard),
            columns: const [
              DataColumn(label: Text('Asesor', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryRed))),
              DataColumn(label: Text('Env.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textLight)), numeric: true),
              DataColumn(label: Text('Apr.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.success)), numeric: true),
              DataColumn(label: Text('Des.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.teal)), numeric: true),
              DataColumn(label: Text('Monto S/', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryRed)), numeric: true),
              DataColumn(label: Text('Tasa', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textLight)), numeric: true),
            ],
            rows: vm.productividad.map((p) => DataRow(cells: [
              DataCell(Text(p.codigoAsesor, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
              DataCell(Text('${p.enviadas}')),
              DataCell(Text('${p.aprobadas}', style: TextStyle(color: p.aprobadas > 0 ? AppColors.success : null))),
              DataCell(Text('${p.desembolsadas}', style: TextStyle(color: p.desembolsadas > 0 ? Colors.teal : null))),
              DataCell(Text('S/ ${p.montoTotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
              DataCell(Text('${p.tasaAprobacion.toStringAsFixed(1)}%',
                  style: TextStyle(color: p.tasaAprobacion >= 50 ? AppColors.success : AppColors.error))),
            ])).toList(),
          ),
        ),
      ],
    ));
  }
}
