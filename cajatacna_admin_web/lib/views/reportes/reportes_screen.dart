import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  Map<String, dynamic>? _mensual;
  Map<String, dynamic>? _agencias;
  bool _loading = true;
  int _anio = DateTime.now().year;
  int _mes = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = context.read<SupabaseService>();
      _mensual = await api.getReporteMensual(anio: _anio, mes: _mes);
      _agencias = await api.getReporteAgencias();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _selectMes() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_anio, _mes),
      firstDate: DateTime(2025, 1),
      lastDate: DateTime(2030, 12),
    );
    if (picked == null) return;
    _anio = picked.year;
    _mes = picked.month;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Reporte del Mes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: _selectMes,
                        icon: const Icon(Icons.calendar_month, size: 18),
                        label: Text('$_anio-${_mes.toString().padLeft(2, '0')}'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_mensual != null) _buildMensualCard(),
                  const SizedBox(height: 32),
                  const Text('Por Agencia', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (_agencias != null) _buildAgenciasTable(),
                ],
              ),
            ),
    );
  }

  Widget _buildMensualCard() {
    final stats = [
      ('Total Solicitudes', '${_mensual!['total_solicitudes'] ?? 0}', AppColors.info),
      ('Desembolsados', '${_mensual!['desembolsados'] ?? 0}', AppColors.success),
      ('Aprobados', '${_mensual!['aprobados'] ?? 0}', AppColors.success),
      ('Rechazados', '${_mensual!['rechazados'] ?? 0}', AppColors.danger),
      ('Pendientes', '${_mensual!['pendientes'] ?? 0}', AppColors.warning),
      ('Monto Desembolsado', 'S/ ${(_mensual!['monto_total_desembolsado'] as num?)?.toStringAsFixed(2) ?? '0'}', AppColors.primaryRed),
    ];
    final hasCharts = stats.any((s) => (int.tryParse(s.$2) ?? 0) > 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 500;
                final children = stats.map((s) => _stat(s.$1, s.$2, s.$3)).toList();
                if (isWide) {
                  return Wrap(spacing: 24, runSpacing: 16, children: children);
                }
                return Column(children: children);
              },
            ),
            if (hasCharts) ...[
              const Divider(),
              const SizedBox(height: 8),
              const Text('Distribución', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SizedBox(
                height: 180,
                child: _buildDonutChart(stats),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDonutChart(List<(String, String, Color)> stats) {
    final sections = stats.where((s) {
      final v = int.tryParse(s.$2);
      return v != null && v > 0;
    }).map((s) {
      final v = int.tryParse(s.$2) ?? 0;
      return PieChartSectionData(value: v.toDouble(), title: '$v', color: s.$3, radius: 40, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12));
    }).toList();
    if (sections.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(flex: 2, child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 25, sectionsSpace: 2))),
        Expanded(
          flex: 3,
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            children: stats.where((s) => (int.tryParse(s.$2) ?? 0) > 0).map((s) => _leyenda(s.$3, '${s.$1} (${s.$2})')).toList(),
          ),
        ),
      ],
    );
  }

  Widget _leyenda(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 11)),
    ]);
  }

  Widget _stat(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildAgenciasTable() {
    final items = _agencias!['items'] as List<dynamic>? ?? [];
    if (items.isEmpty) return const Text('Sin datos', style: TextStyle(color: Colors.grey));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Agencia')),
            DataColumn(label: Text('Departamento')),
            DataColumn(label: Text('Asesores')),
            DataColumn(label: Text('Desembolsado'), numeric: true),
            DataColumn(label: Text('Solic. Mes'), numeric: true),
          ],
          rows: items.map((a) {
            final ag = a as Map<String, dynamic>;
            return DataRow(cells: [
              DataCell(Text(ag['agencia_nombre']?.toString() ?? '')),
              DataCell(Text(ag['departamento']?.toString() ?? '')),
              DataCell(Text('${ag['total_asesores'] ?? 0}')),
              DataCell(Text('S/ ${(ag['total_desembolsado'] as num?)?.toStringAsFixed(2) ?? '0'}')),
              DataCell(Text('${ag['solicitudes_mes'] ?? 0}')),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}
