import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/home_viewmodel.dart';
import 'cuenta_detalle_screen.dart';

class CuentasScreen extends StatelessWidget {
  const CuentasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.cuentas.isEmpty) {
      return const Center(child: Text('No tienes cuentas de ahorro'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.cuentas.length,
      itemBuilder: (_, i) {
        final c = vm.cuentas[i];
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => CuentaDetalleScreen(cuenta: c),
            )),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0x1A4CAF50),
                    child: Icon(Icons.account_balance_wallet, color: Color(0xFF4CAF50)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cuenta de Ahorros', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(c['numero_cuenta'] as String? ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'S/ ${(c['saldo'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF4CAF50)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
