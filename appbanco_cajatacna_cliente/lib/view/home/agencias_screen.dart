import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../ui/theme/app_theme.dart';

class AgenciasScreen extends StatelessWidget {
  const AgenciasScreen({super.key});

  IconData _iconoTipo(String tipo) {
    switch (tipo) {
      case 'agencia': return Icons.account_balance;
      case 'oficina_especial': return Icons.business;
      case 'ventanilla': return Icons.store;
      default: return Icons.location_on;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agencias')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: context.read<SupabaseService>().getAgencias(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final agencias = snap.data ?? [];
          if (agencias.isEmpty) {
            return const Center(child: Text('No hay agencias disponibles'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: agencias.length,
            itemBuilder: (_, i) {
              final a = agencias[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryRed.withAlpha(26),
                    child: Icon(_iconoTipo(a['tipo'] as String? ?? ''), color: AppColors.primaryRed),
                  ),
                  title: Text(a['nombre'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${a['direccion'] ?? ''}\n${a['distrito'] ?? ''}, ${a['provincia'] ?? ''}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
