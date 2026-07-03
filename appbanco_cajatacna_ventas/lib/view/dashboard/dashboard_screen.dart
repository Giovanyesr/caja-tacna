import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/dashboard_viewmodel.dart';
import '../../viewmodel/auth_oficial_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/components/ct_widgets.dart';
import '../m4/campanas_screen.dart';
import '../m4/pre_evaluacion_screen.dart';
import '../m10/mora_list_screen.dart';
import '../m11/reporte_productividad_screen.dart';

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

  bool _esSupervisor() {
    final a = context.read<AuthOficialViewModel>().asesor;
    return a != null && a.esSupervisor;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    if (vm.isLoading) return const Center(child: CircularProgressIndicator());
    if (vm.dashboard == null) return const CtEmptyState(message: 'No se pudo cargar el dashboard', icon: Icons.dashboard);

    final d = vm.dashboard!;
    return RefreshIndicator(
      onRefresh: () => vm.loadDashboard(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildResumen(d),
          const SizedBox(height: 8),
          _buildScoring(d),
          const SizedBox(height: 8),
          _buildEmbudo(d),
          if (d.tendencia.isNotEmpty) ...[const SizedBox(height: 8), _buildTendencia(d)],
          const SizedBox(height: 8),
          _buildAcciones(),
        ],
      ),
    );
  }

  Widget _buildResumen(dynamic d) {
    return CtCard(
      withGoldBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CtSectionHeader(title: 'Resumen del Mes'),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            CtStatIndicator(label: 'Usuarios', value: '${d.usuarios.totalUsuarios}', color: AppColors.info, icon: Icons.people),
            CtStatIndicator(label: 'Clientes', value: '${d.usuarios.totalClientes}', color: Colors.teal, icon: Icons.person),
            CtStatIndicator(label: 'Asesores', value: '${d.usuarios.totalAsesores}', color: AppColors.primaryRed, icon: Icons.badge),
          ]),
        ],
      ),
    );
  }

  Widget _buildScoring(dynamic d) {
    return CtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CtSectionHeader(title: 'Scoring', color: AppColors.info),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            CtStatIndicator(label: 'Score Prom.', value: d.scoring.scorePromedio.toStringAsFixed(1), color: AppColors.primaryRed),
            CtStatIndicator(label: 'Premium (A/B)', value: '${d.scoring.clientesPremium}', color: Colors.green),
            CtStatIndicator(label: 'Riesgo (D/E)', value: '${d.scoring.clientesRiesgo}', color: Colors.red),
          ]),
        ],
      ),
    );
  }

  Widget _buildEmbudo(dynamic d) {
    return CtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CtSectionHeader(title: 'Embudo de Colocación', color: Colors.teal),
          ...d.embudo.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.asesor, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6, runSpacing: 4,
                  children: [
                    _chip('Fichas: ${e.fichasTotal}', Colors.blue),
                    _chip('Completadas: ${e.completadas}', Colors.green),
                    _chip('Pre-aprob: ${e.preAprobados}', Colors.orange),
                    _chip('Aprob: ${e.aprobados}', Colors.teal),
                    _chip('Desemb: ${e.desembolsados}', AppColors.primaryRed),
                    Text('S/ ${e.montoDesembolsado.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                  ],
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTendencia(dynamic d) {
    return CtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CtSectionHeader(title: 'Tendencia (6 meses)', color: Colors.amber),
          ...d.tendencia.map((t) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(width: 100, child: Text(t.mes, style: const TextStyle(fontSize: 12, color: AppColors.textLight))),
                Expanded(child: LinearProgressIndicator(
                  value: (t.fichas / 50).clamp(0.0, 1.0),
                  backgroundColor: AppColors.surfaceCard,
                  color: AppColors.primaryRed,
                )),
                const SizedBox(width: 8),
                Text('${t.fichas}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAcciones() {
    return CtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CtSectionHeader(title: 'Gestión Comercial', color: AppColors.primaryRed),
          _actionItem(Icons.campaign, 'Campañas activas', 'Promociones y alertas', Colors.orange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CampanasScreen()))),
          _actionItem(Icons.assessment, 'Pre-evaluar prospecto', 'Evaluación rápida en campo', Colors.blue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PreEvaluacionScreen()))),
          _actionItem(Icons.warning_amber_rounded, 'Cartera Vencida', 'Gestión de cobranza', Colors.red, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoraListScreen()))),
          if (_esSupervisor())
            _actionItem(Icons.bar_chart, 'Productividad Mensual', 'Reporte de asesores', Colors.teal, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReporteProductividadScreen()))),
        ],
      ),
    );
  }

  Widget _actionItem(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                  ],
                )),
                const Icon(Icons.chevron_right, color: AppColors.textLight, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500)),
    );
  }
}
