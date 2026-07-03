import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../ui/theme/app_theme.dart';

class CuentaDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> cuenta;
  const CuentaDetalleScreen({super.key, required this.cuenta});

  @override
  State<CuentaDetalleScreen> createState() => _CuentaDetalleScreenState();
}

class _CuentaDetalleScreenState extends State<CuentaDetalleScreen> {
  List<Map<String, dynamic>> _movimientos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMovimientos();
  }

  Future<void> _loadMovimientos() async {
    try {
      final api = context.read<SupabaseService>();
      final userId = api.client.auth.currentUser?.id;
      if (userId != null) {
        final mov = await api.client
            .from('movimientos_mensuales')
            .select('periodo, total_creditos, total_debitos, saldo_promedio')
            .eq('user_id', userId)
            .order('periodo', ascending: false)
            .limit(12);
        _movimientos = mov.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      debugPrint('Error al cargar movimientos: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cuenta;
    final saldo = (c['saldo'] as num?)?.toDouble() ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Cuenta de Ahorros')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(Icons.account_balance_wallet, size: 48, color: Color(0xFF4CAF50)),
                    const SizedBox(height: 12),
                    Text(c['numero_cuenta'] as String? ?? '', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('S/ ${saldo.toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF4CAF50))),
                    const Text('Saldo disponible', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            if (_movimientos.length >= 2) ...[
              const SizedBox(height: 24),
              const Text('Evolución del saldo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, top: 8),
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade300)),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _movimientos.reversed.toList().asMap().entries.map((e) =>
                            FlSpot(e.key.toDouble(), (e.value['saldo_promedio'] as num?)?.toDouble() ?? 0)
                          ).toList(),
                          isCurved: true,
                          color: const Color(0xFF4CAF50),
                          barWidth: 2,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: true, color: const Color(0xFF4CAF50).withAlpha(30)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text('Últimos movimientos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_movimientos.isEmpty)
              const Text('Sin movimientos registrados', style: TextStyle(color: Colors.grey))
            else
              ..._movimientos.map((m) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.swap_horiz, color: AppColors.primaryRed),
                  title: Text('Periodo ${m['periodo']}'),
                  subtitle: Text('Ingresos: S/ ${(m['total_creditos'] as num?)?.toStringAsFixed(2) ?? '0'}'),
                  trailing: Text('S/ ${(m['saldo_promedio'] as num?)?.toStringAsFixed(2) ?? '0'}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
