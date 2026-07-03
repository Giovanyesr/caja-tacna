import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/estado_viewmodel.dart';
import '../../model/solicitud_credito.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/components/ct_widgets.dart';
import '../m6/documentos_screen.dart';
import '../m7/buro_consulta_screen.dart';
import '../m8/transmision_screen.dart';
import 'solicitud_wizard_screen.dart';
import 'simulador_screen.dart';
import 'solicitud_detalle_screen.dart';

class SolicitudListScreen extends StatefulWidget {
  const SolicitudListScreen({super.key});
  @override
  State<SolicitudListScreen> createState() => _SolicitudListScreenState();
}

class _SolicitudListScreenState extends State<SolicitudListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<EstadoViewModel>();
      vm.loadSolicitudes();
      vm.suscribirseRealtime();
    });
  }

  @override
  void dispose() {
    context.read<EstadoViewModel>().cancelarSuscripcion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstadoViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitudes del Mes'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: vm.notificacionesNoLeidas > 0,
              label: Text('${vm.notificacionesNoLeidas}', style: const TextStyle(fontSize: 10)),
              child: const Icon(Icons.notifications_outlined),
            ),
            tooltip: 'Notificaciones',
            onPressed: () => vm.loadNotificaciones(),
          ),
          IconButton(icon: const Icon(Icons.verified_user_outlined), tooltip: 'Buró / Listas',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BuroConsultaScreen()))),
          IconButton(icon: const Icon(Icons.calculate_outlined), tooltip: 'Simulador',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SimuladorScreen()))),
          IconButton(icon: const Icon(Icons.add_circle_outline, color: AppColors.primaryRed), tooltip: 'Nueva solicitud',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SolicitudWizardScreen()))),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [_buildTabs(vm), Expanded(child: _buildTabContent(vm))]),
    );
  }

  Widget _buildTabs(EstadoViewModel vm) {
    final tabs = [
      _TabData('Todas', vm.solicitudes.length, AppColors.info),
      _TabData('En Comité', vm.totalEnviadas, const Color(0xFF283593)),
      _TabData('Aprobadas', vm.totalAprobadas, AppColors.success),
      _TabData('Desemb.', vm.totalDesembolsadas, const Color(0xFF00695C)),
      _TabData('Rechaz.', vm.totalRechazadas, AppColors.error),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(tabs.length, (i) {
            final t = tabs[i];
            final selected = vm.selectedTab == i;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => vm.setTab(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? t.color.withAlpha(25) : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: selected ? t.color.withAlpha(100) : AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(t.label, style: TextStyle(
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        color: selected ? t.color : AppColors.textLight,
                        fontSize: 13,
                      )),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: selected ? t.color : AppColors.textLight.withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(_abreviar(t.count), style: const TextStyle(fontSize: 10, color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  String _abreviar(int n) => n > 99 ? '99+' : '$n';

  Widget _buildTabContent(EstadoViewModel vm) {
    final list = vm.solicitudesFiltradas;
    if (list.isEmpty) return const CtEmptyState(message: 'No hay solicitudes en esta categoría');
    return RefreshIndicator(
      onRefresh: () => vm.loadSolicitudes(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: list.length + 1,
        itemBuilder: (ctx, i) {
          if (i == 0) return _buildIndicadores(vm);
          return _SolicitudTile(solicitud: list[i - 1]);
        },
      ),
    );
  }

  Widget _buildIndicadores(EstadoViewModel vm) {
    return CtCard(
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        CtStatIndicator(label: 'Enviadas', value: '${vm.totalEnviadas}', color: AppColors.info),
        CtStatIndicator(label: 'Aprobadas', value: '${vm.totalAprobadas}', color: AppColors.success),
        CtStatIndicator(label: 'Desembolsadas', value: '${vm.totalDesembolsadas}', color: Colors.teal),
        CtStatIndicator(label: 'Rechazadas', value: '${vm.totalRechazadas}', color: AppColors.error),
      ]),
    );
  }
}

class _TabData {
  final String label;
  final int count;
  final Color color;
  _TabData(this.label, this.count, this.color);
}

class _SolicitudTile extends StatelessWidget {
  final SolicitudCredito solicitud;
  const _SolicitudTile({required this.solicitud});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.estadoColor(solicitud.estado);
    return CtCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => SolicitudDetalleScreen(solicitud: solicitud),
      )),
      child: Row(
        children: [
          Container(
            width: 3, height: 44,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: color.withAlpha(25),
            radius: 18,
            child: Text(solicitud.nombres.isNotEmpty ? solicitud.nombres[0].toUpperCase() : '?',
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(solicitud.nombreCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    CtStatusBadge(label: solicitud.estadoLabel, color: color, fontSize: 9),
                    const SizedBox(width: 6),
                    Text('S/ ${solicitud.montoSolicitado.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textLight),
            onSelected: (v) {
              if (v == 'buro') Navigator.push(context, MaterialPageRoute(builder: (_) => BuroConsultaScreen(documentoInicial: solicitud.documento, nombreInicial: solicitud.nombreCompleto)));
              if (v == 'docs') Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentosScreen(solicitudId: solicitud.id)));
              if (v == 'transmitir') Navigator.push(context, MaterialPageRoute(builder: (_) => TransmisionScreen(solicitudId: solicitud.id)));
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'buro', child: ListTile(leading: Icon(Icons.verified_user, size: 18), title: Text('Buró', style: TextStyle(fontSize: 13)), dense: true)),
              const PopupMenuItem(value: 'docs', child: ListTile(leading: Icon(Icons.description, size: 18), title: Text('Documentos', style: TextStyle(fontSize: 13)), dense: true)),
              PopupMenuItem(value: 'transmitir', child: ListTile(leading: Icon(Icons.cloud_upload, size: 18, color: solicitud.estado == 'borrador' || solicitud.estado == 'enviado' ? Colors.grey : null), title: Text('Transmitir', style: TextStyle(fontSize: 13, color: solicitud.estado == 'borrador' || solicitud.estado == 'enviado' ? Colors.grey : null)), dense: true)),
            ],
          ),
        ],
      ),
    );
  }
}
