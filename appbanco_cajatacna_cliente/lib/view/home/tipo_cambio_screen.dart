import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../ui/theme/app_theme.dart';

class TipoCambioScreen extends StatelessWidget {
  const TipoCambioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tipo de Cambio')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: context.read<SupabaseService>().getTiposCambio(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final tipos = snap.data ?? [];
          if (tipos.isEmpty) {
            return const Center(child: Text('No disponible'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tipos.length,
            itemBuilder: (_, i) {
              final t = tipos[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.currency_exchange, color: AppColors.accentBlue, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${t['moneda_origen']} → ${t['moneda_destino']}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('Compra: S/ ${(t['compra'] as num?)?.toStringAsFixed(4) ?? '-'}'),
                            Text('Venta: S/ ${(t['venta'] as num?)?.toStringAsFixed(4) ?? '-'}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
