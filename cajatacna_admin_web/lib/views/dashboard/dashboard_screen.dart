import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../widgets/kpi_card.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardViewModel>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(vm.error!, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () => vm.loadDashboard(), child: const Text('Reintentar')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: vm.loadDashboard,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Resumen General', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        _buildKpiGrid(vm),
                        const SizedBox(height: 32),
                        _buildChartsRow(vm),
                        const SizedBox(height: 32),
                        if (vm.productividad.isNotEmpty) ...[
                          const Text('Productividad de Asesores', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildProductividadTable(vm),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildChartsRow(DashboardViewModel vm) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildColocacionesChart(vm)),
              const SizedBox(width: 24),
              Expanded(child: _buildEstadosChart(vm)),
            ],
          );
        }
        return Column(children: [
          _buildColocacionesChart(vm),
          const SizedBox(height: 24),
          _buildEstadosChart(vm),
        ]);
      },
    );
  }

  Widget _buildColocacionesChart(DashboardViewModel vm) {
    final data = vm.colocacionesMensuales;
    if (data.isEmpty) return const SizedBox.shrink();
    final maxY = data.fold<double>(0, (s, e) => s > (e['total'] as num).toDouble() ? s : (e['total'] as num).toDouble());
    final spots = data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['total'] as num).toDouble())).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Colocaciones Mensuales', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: maxY > 0 ? maxY / 4 : 1),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 50, getTitlesWidget: (v, _) => Text('S/${(v as int).toStringAsFixed(0)}', style: const TextStyle(fontSize: 10)))),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 1, getTitlesWidget: (v, _) {
                      final idx = v.toInt();
                      if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                      return Padding(padding: const EdgeInsets.only(top: 8), child: Text(data[idx]['mes'].toString().substring(5), style: const TextStyle(fontSize: 10)));
                    })),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(spots: spots, isCurved: true, color: AppColors.primaryRed, barWidth: 3, dotData: FlDotData(show: true), belowBarData: BarAreaData(show: true, color: AppColors.primaryRed.withAlpha(30))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadosChart(DashboardViewModel vm) {
    final total = int.tryParse(vm.solicitudesPendientes) ?? 0;
    final desembolsados = int.tryParse(vm.totalDesembolsado.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
    if (total == 0 && desembolsados == 0) return const SizedBox.shrink();
    final sections = [
      PieChartSectionData(value: total.toDouble(), title: '$total', color: AppColors.warning, radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      PieChartSectionData(value: desembolsados.toDouble(), title: '$desembolsados', color: AppColors.success, radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Solicitudes por Estado', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 30, sectionsSpace: 2)),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _leyenda(AppColors.warning, 'Pendientes ($total)'),
                      const SizedBox(height: 8),
                      _leyenda(AppColors.success, 'Desembolsados ($desembolsados)'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _leyenda(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(fontSize: 12)),
    ]);
  }

  Widget _buildKpiGrid(DashboardViewModel vm) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 600 ? 3 : 2);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.6,
          children: [
            KpiCard(title: 'Total Desembolsado', value: vm.totalDesembolsado, icon: Icons.account_balance, color: AppColors.success),
            KpiCard(title: 'Clientes Activos', value: vm.clientesActivos, icon: Icons.people, color: AppColors.info),
            KpiCard(title: 'Solicitudes Pendientes', value: vm.solicitudesPendientes, icon: Icons.pending_actions, color: AppColors.warning),
            KpiCard(title: 'Asesores Activos', value: vm.asesoresActivos, icon: Icons.badge, color: AppColors.accent),
            KpiCard(title: 'Morosidad', value: vm.morosidad, icon: Icons.warning_amber, color: AppColors.danger),
            KpiCard(title: 'Colocaciones del Mes', value: vm.colocacionesMes, icon: Icons.trending_up, color: AppColors.success),
            KpiCard(title: 'Monto Promedio', value: vm.montoPromedio, icon: Icons.attach_money, color: AppColors.info),
          ],
        );
      },
    );
  }

  Widget _buildProductividadTable(DashboardViewModel vm) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Código')),
            DataColumn(label: Text('Nombre')),
            DataColumn(label: Text('Desembolsados')),
            DataColumn(label: Text('Pendientes')),
            DataColumn(label: Text('Monto Total'), numeric: true),
          ],
          rows: vm.productividad.map((p) {
            final item = p as Map<String, dynamic>;
            return DataRow(cells: [
              DataCell(Text(item['codigo']?.toString() ?? '')),
              DataCell(Text(item['nombre']?.toString() ?? '')),
              DataCell(Text('${item['desembolsados'] ?? 0}')),
              DataCell(Text('${item['pendientes'] ?? 0}')),
              DataCell(Text('S/ ${(item['monto_total'] as num?)?.toStringAsFixed(2) ?? '0'}')),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}
