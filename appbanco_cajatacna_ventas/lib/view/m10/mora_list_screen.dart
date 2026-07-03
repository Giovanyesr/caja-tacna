import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/cobranza_viewmodel.dart';
import '../../model/cartera_vencida.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/components/ct_widgets.dart';
import 'gestion_cobranza_form.dart';

class MoraListScreen extends StatefulWidget {
  const MoraListScreen({super.key});
  @override
  State<MoraListScreen> createState() => _MoraListScreenState();
}

class _MoraListScreenState extends State<MoraListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<CobranzaViewModel>().loadCartera());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CobranzaViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cartera Vencida'),
          actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () => vm.loadCartera())]),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => vm.loadCartera(),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                _buildResumen(vm),
                const SizedBox(height: 12),
                if (vm.rojas.isNotEmpty) _buildGrupo('Recuperación urgente', vm.rojas, Colors.red),
                if (vm.naranjas.isNotEmpty) _buildGrupo('Gestión prioritaria', vm.naranjas, Colors.orange),
                if (vm.amarillas.isNotEmpty) _buildGrupo('Seguimiento preventivo', vm.amarillas, Colors.amber),
                if (vm.cartera.isEmpty) const CtEmptyState(message: 'Sin cartera vencida', icon: Icons.check_circle),
              ]),
            ),
    );
  }

  Widget _buildResumen(CobranzaViewModel vm) {
    return CtCard(
      withGoldBorder: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CtSectionHeader(title: 'Resumen de Mora'),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          CtStatIndicator(label: 'Total Vencido', value: 'S/ ${vm.totalVencido.toStringAsFixed(0)}', color: Colors.red, icon: Icons.warning),
          CtStatIndicator(label: 'Amarillo', value: '${vm.amarillas.length}', color: Colors.amber),
          CtStatIndicator(label: 'Naranja', value: '${vm.naranjas.length}', color: Colors.orange),
          CtStatIndicator(label: 'Rojo', value: '${vm.rojas.length}', color: Colors.red),
        ]),
      ]),
    );
  }

  Widget _buildGrupo(String titulo, List<CarteraVencida> items, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
        child: Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 8),
          Text(titulo, style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 14)),
          const SizedBox(width: 8),
          Text('(${items.length})', style: const TextStyle(color: AppColors.textLight, fontSize: 12)),
        ]),
      ),
      ...items.map((c) => _MoraTile(cartera: c)),
    ]);
  }
}

class _MoraTile extends StatelessWidget {
  final CarteraVencida cartera;
  const _MoraTile({required this.cartera});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.semaforoColor(cartera.diasMora);
    return CtCard(
      margin: 4,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GestionCobranzaFormScreen(cartera: cartera))),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text('${cartera.diasMora}d', style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cartera.nombreCliente, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            const SizedBox(height: 2),
              Text(cartera.documento ?? '---', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
          ],
        )),
        Text('S/ ${cartera.saldoVencido.toStringAsFixed(0)}',
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.textLight),
      ]),
    );
  }
}
