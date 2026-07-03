import 'package:flutter/material.dart';
import '../../ui/theme/app_theme.dart';

class SolicitudConfirmScreen extends StatelessWidget {
  final String numeroExpediente;
  const SolicitudConfirmScreen({super.key, required this.numeroExpediente});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitud Creada')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, size: 80, color: Colors.green.shade700),
              const SizedBox(height: 24),
              Text('¡Solicitud creada con éxito!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Número de expediente:', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text(numeroExpediente, style: TextStyle(fontSize: 24, color: AppColors.primaryRed, fontWeight: FontWeight.w600)),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text('Volver al inicio'),
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, minimumSize: const Size.fromHeight(48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
