import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../ui/theme/app_theme.dart';
import 'pago_tarjeta_screen.dart';

class TarjetaDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> tarjeta;
  const TarjetaDetalleScreen({super.key, required this.tarjeta});

  @override
  State<TarjetaDetalleScreen> createState() => _TarjetaDetalleScreenState();
}

class _TarjetaDetalleScreenState extends State<TarjetaDetalleScreen> {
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
            .select('periodo, total_creditos, total_debitos, saldo_promedio, num_pagos_puntual, num_pagos_tardio')
            .eq('user_id', userId)
            .order('periodo', ascending: false)
            .limit(12);
        _movimientos = mov.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      debugPrint('Error al cargar historial: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tarjeta;
    final deuda = (t['saldo_deuda'] as num?)?.toDouble() ?? 0;
    final limite = (t['limite_credito'] as num?)?.toDouble() ?? 0;
    final disponible = limite - deuda;

    return Scaffold(
      appBar: AppBar(title: const Text('Tarjeta de Crédito')),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.credit_card, size: 32, color: Color(0xFF1976D2)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.accentBlue.withAlpha(26), borderRadius: BorderRadius.circular(4)),
                          child: const Text('VISA', style: TextStyle(color: AppColors.accentBlue, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('**** ${(t['numero_tarjeta'] as String? ?? '').substring(12)}', style: const TextStyle(fontSize: 18, letterSpacing: 2)),
                    const Divider(height: 32),
                    _infoRow('Límite', 'S/ ${limite.toStringAsFixed(2)}'),
                    _infoRow('Deuda actual', 'S/ ${deuda.toStringAsFixed(2)}', AppColors.primaryRed),
                    _infoRow('Disponible', 'S/ ${disponible.toStringAsFixed(2)}', Colors.green.shade700),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: limite > 0 ? deuda / limite : 0,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(deuda / limite > 0.8 ? AppColors.primaryRed : Colors.green.shade500),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.payment),
                label: const Text('Pagar Tarjeta'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => PagoTarjetaScreen(tarjeta: widget.tarjeta),
                )).then((_) {
                  if (mounted) setState(() => _loadMovimientos());
                }),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Historial de pagos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_movimientos.isEmpty)
              const Text('Sin movimientos registrados', style: TextStyle(color: Colors.grey))
            else
              ..._movimientos.map((m) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.payment, size: 18)),
                  title: Text('Periodo ${m['periodo']}'),
                  subtitle: Text('${m['num_pagos_puntual'] ?? 0} a tiempo · ${m['num_pagos_tardio'] ?? 0} tardíos'),
                  trailing: Text('S/ ${(m['total_debitos'] as num?)?.toStringAsFixed(2) ?? '0'}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: valueColor)),
      ]),
    );
  }
}
