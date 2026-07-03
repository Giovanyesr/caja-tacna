import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/campana_viewmodel.dart';
import '../../model/campana.dart';

class CampanasScreen extends StatefulWidget {
  const CampanasScreen({super.key});

  @override
  State<CampanasScreen> createState() => _CampanasScreenState();
}

class _CampanasScreenState extends State<CampanasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CampanaViewModel>().loadCampanas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CampanaViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Campañas Activas')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.campanas.isEmpty
              ? const Center(child: Text('No hay campañas activas'))
              : RefreshIndicator(
                  onRefresh: () => vm.loadCampanas(),
                  child: ListView.builder(
                    itemCount: vm.campanas.length,
                    itemBuilder: (_, i) => _CampanaCard(
                      campana: vm.campanas[i],
                      onGestionar: () => vm.gestionar(vm.campanas[i].id),
                    ),
                  ),
                ),
    );
  }
}

class _CampanaCard extends StatelessWidget {
  final Campana campana;
  final VoidCallback onGestionar;

  const _CampanaCard({required this.campana, required this.onGestionar});

  @override
  Widget build(BuildContext context) {
    final dias = campana.diasRestantes;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _colorTipo(),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(campana.tipoLabel, style: const TextStyle(color: Colors.white, fontSize: 11)),
                ),
                const Spacer(),
                _diasRestantes(dias),
              ],
            ),
            const SizedBox(height: 8),
            Text(campana.clienteNombre ?? 'Cliente', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('S/ ${campana.montoOfertado.toStringAsFixed(0)}', style: const TextStyle(color: Colors.amber, fontSize: 18)),
            if (campana.tasaOfertada != null)
              Text('TEA: ${campana.tasaOfertada!.toStringAsFixed(2)}%', style: const TextStyle(color: Colors.white54)),
            if (campana.producto != null)
              Text(campana.producto!, style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: campana.gestionada ? null : onGestionar,
                child: Text(campana.gestionada ? 'Gestionada' : 'Gestionar ahora'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorTipo() {
    switch (campana.tipoCampana) {
      case 'renovacion': return Colors.blue;
      case 'ampliacion': return Colors.green;
      case 'producto_paralelo': return Colors.orange;
      default: return Colors.grey;
    }
  }

  Widget _diasRestantes(int dias) {
    Color color = dias > 7 ? Colors.green : (dias > 3 ? Colors.orange : Colors.red);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(4)),
      child: Text('$dias días', style: TextStyle(color: color, fontSize: 12)),
    );
  }
}
