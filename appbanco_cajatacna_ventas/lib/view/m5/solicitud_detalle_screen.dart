import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/solicitud_credito.dart';
import '../../model/solicitud_evento.dart';
import '../../viewmodel/estado_viewmodel.dart';
import '../../services/supabase_service.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/components/ct_widgets.dart';
import '../../utils/pdf_generator.dart';
import '../m6/documentos_screen.dart';
import '../m7/buro_consulta_screen.dart';
import '../m4/pre_evaluacion_screen.dart';
import 'decision_comite_screen.dart';
import 'desembolso_screen.dart';
import 'registrar_visita_screen.dart';

class SolicitudDetalleScreen extends StatefulWidget {
  final SolicitudCredito solicitud;
  const SolicitudDetalleScreen({super.key, required this.solicitud});
  @override
  State<SolicitudDetalleScreen> createState() => _SolicitudDetalleScreenState();
}

class _SolicitudDetalleScreenState extends State<SolicitudDetalleScreen> {
  final _notaCtrl = TextEditingController();
  int _section = 0;
  String _estado = '';

  String get _estadoLabel {
    switch (_estado) {
      case 'borrador': return 'Borrador';
      case 'pendiente_envio': return 'Pendiente de envío';
      case 'enviado': return 'Enviado';
      case 'recibido_comite': return 'Recibido en comité';
      case 'en_comite': return 'En comité';
      case 'en_evaluacion': return 'En evaluación';
      case 'aprobado': return 'Aprobado';
      case 'condicionado': return 'Condicionado';
      case 'rechazado': return 'Rechazado';
      case 'desembolsado': return 'Desembolsado';
      default: return _estado;
    }
  }

  @override
  void initState() {
    _estado = widget.solicitud.estado;
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<EstadoViewModel>();
      vm.loadHistorial(widget.solicitud.id);
      vm.loadNotas(widget.solicitud.id);
    });
  }

  @override
  void dispose() {
    _notaCtrl.dispose();
    super.dispose();
  }

  Widget _buildBottomActions() {
    if (_estado == 'enviado') {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Recepcionar Solicitud (Paso 2)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () async {
              final api = context.read<SupabaseService>();
              final result = await api.recepcionarSolicitud(widget.solicitud.id);
              if (!mounted) return;
              if (result['exito'] == true) {
                setState(() => _estado = 'recibido_comite');
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Solicitud recepcionada'),
                  backgroundColor: Colors.green,
                ));
                final vm = context.read<EstadoViewModel>();
                vm.loadHistorial(widget.solicitud.id);
                vm.loadSolicitudes();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(result['mensaje'] ?? 'Error'), backgroundColor: Colors.red,
                ));
              }
            },
          ),
        ),
      );
    }
    if (_estado == 'recibido_comite') {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.travel_explore),
                label: const Text('Registrar Visita en Campo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                ),
                onPressed: () async {
                  final result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => RegistrarVisitaScreen(solicitudId: widget.solicitud.id, clienteNombre: widget.solicitud.nombreCompleto)),
                  );
                  if (result == true && mounted) {
                    final vm = context.read<EstadoViewModel>();
                    vm.loadHistorial(widget.solicitud.id);
                    vm.loadSolicitudes();
                  }
                },
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.cloud_upload),
                label: const Text('Promover a Comité'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade700,
                ),
                onPressed: () async {
                  final api = context.read<SupabaseService>();
                  final result = await api.promoverAComite(widget.solicitud.id);
                  if (!mounted) return;
                  if (result['exito'] == true) {
                    setState(() => _estado = 'en_evaluacion');
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Solicitud promovida a comité'),
                      backgroundColor: Colors.green,
                    ));
                    final vm = context.read<EstadoViewModel>();
                    vm.loadHistorial(widget.solicitud.id);
                    vm.loadSolicitudes();
                  } else {
                    final errores = result['errores'] as List? ?? [];
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(errores.isNotEmpty ? errores.join(', ') : (result['mensaje'] ?? 'Error')),
                      backgroundColor: Colors.red,
                    ));
                  }
                },
              ),
            ),
          ]),
        ),
      );
    }
    if (_estado == 'en_evaluacion') {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.gavel),
            label: const Text('Registrar Decisión del Comité'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple.shade700,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => DecisionComiteScreen(
                  solicitudId: widget.solicitud.id, clienteNombre: widget.solicitud.nombreCompleto,
                  montoSolicitado: widget.solicitud.montoSolicitado, plazoMeses: widget.solicitud.plazoMeses,
                )),
              );
              if (result == true && mounted) {
                setState(() => _estado = 'aprobado');
                final vm = context.read<EstadoViewModel>();
                vm.loadHistorial(widget.solicitud.id);
                vm.loadSolicitudes();
              }
            },
          ),
        ),
      );
    }
    if (_estado == 'aprobado' || _estado == 'condicionado') {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.account_balance),
            label: const Text('Registrar Desembolso y Cronograma'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => DesembolsoScreen(
                  solicitudId: widget.solicitud.id, clienteNombre: widget.solicitud.nombreCompleto,
                  montoAprobado: widget.solicitud.montoSolicitado, plazoMeses: widget.solicitud.plazoMeses,
                  cuotaEstimada: widget.solicitud.cuotaEstimada,
                )),
              );
              if (result == true && mounted) {
                setState(() => _estado = 'desembolsado');
                final vm = context.read<EstadoViewModel>();
                vm.loadHistorial(widget.solicitud.id);
                vm.loadSolicitudes();
              }
            },
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.solicitud;
    return Scaffold(
      appBar: AppBar(title: Text(s.nombreCompleto), actions: [
        IconButton(icon: const Icon(Icons.share), tooltip: 'Compartir estado',
            onPressed: () => PdfGenerator.compartirEstado(s)),
        IconButton(icon: const Icon(Icons.description_outlined), tooltip: 'Documentos',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentosScreen(solicitudId: s.id)))),
        IconButton(icon: const Icon(Icons.verified_user_outlined), tooltip: 'Buró',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BuroConsultaScreen(documentoInicial: s.documento, nombreInicial: s.nombreCompleto)))),
        IconButton(icon: const Icon(Icons.assistant_outlined), tooltip: 'Pre-Evaluación',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PreEvaluacionScreen()))),
      ]),
      bottomNavigationBar: _buildBottomActions(),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _buildEstadoCard(),
        const SizedBox(height: 12),
        _buildSectionSelector(),
        const SizedBox(height: 12),
        if (_section == 0) _buildInfo(s, 'Datos del Solicitante', [
          CtInfoRow(label: 'Documento', value: s.documento ?? '---'),
          CtInfoRow(label: 'Teléfono', value: s.telefono ?? '---'),
          CtInfoRow(label: 'Correo', value: s.correo ?? '---'),
          CtInfoRow(label: 'Estado Civil', value: s.estadoCivil ?? '---'),
          CtInfoRow(label: 'Fecha Nac.', value: s.fechaNacimiento ?? '---'),
          CtInfoRow(label: 'Grado Inst.', value: s.gradoInstruccion ?? '---'),
        ]),
        if (_section == 1) _buildInfo(s, 'Condiciones del Crédito', [
          CtInfoRow(label: 'Negocio', value: s.nombreNegocio ?? '---'),
          CtInfoRow(label: 'Tipo', value: s.tipoNegocio ?? '---'),
          CtInfoRow(label: 'Destino', value: s.destinoCredito ?? '---'),
          CtInfoRow(label: 'Monto', value: 'S/ ${s.montoSolicitado.toStringAsFixed(2)}', valueColor: AppColors.primaryRed),
          CtInfoRow(label: 'Plazo', value: '${s.plazoMeses} meses'),
          CtInfoRow(label: 'Cuota', value: 'S/ ${s.cuotaEstimada.toStringAsFixed(2)}'),
          CtInfoRow(label: 'Total a Pagar', value: 'S/ ${s.totalPagar.toStringAsFixed(2)}'),
          CtInfoRow(label: 'TEM', value: '${s.tasaMensual.toStringAsFixed(2)}%'),
        ]),
        if (_section == 2) _buildTimeline(context),
        if (_section == 3) _buildNotas(context, s.id),
        if (_section == 4) _buildDocs(context, s.id),
      ]),
    );
  }

  Widget _buildEstadoCard() {
    final s = widget.solicitud;
    final color = AppColors.estadoColor(_estado);
    return CtCard(
      withGoldBorder: true,
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withAlpha(25)),
          child: Icon(_iconEstado(_estado), color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_estadoLabel, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
            const SizedBox(height: 2),
            Row(children: [
              Text('S/ ${s.montoSolicitado.toStringAsFixed(0)} · ${s.plazoMeses} meses',
                  style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
              if (s.numeroExpediente != null) ...[
                const SizedBox(width: 8),
                Text(s.numeroExpediente!, style: const TextStyle(fontSize: 11, color: AppColors.primaryRed)),
              ],
            ]),
          ],
        )),
      ]),
    );
  }

  Widget _buildSectionSelector() {
    final sections = ['Datos', 'Crédito', 'Timeline', 'Notas', 'Docs'];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sections.length,
        separatorBuilder: (a, b) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final sel = _section == i;
          return ChoiceChip(
            label: Text(sections[i], style: TextStyle(fontSize: 12, color: sel ? AppColors.primaryRed : AppColors.textLight)),
            selected: sel,
            selectedColor: AppColors.primaryRed.withAlpha(25),
            onSelected: (_) => setState(() => _section = i),
            side: BorderSide(color: sel ? AppColors.primaryRed.withAlpha(100) : AppColors.borderLight),
          );
        },
      ),
    );
  }

  Widget _buildInfo(SolicitudCredito s, String title, List<Widget> rows) {
    return CtCard(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [CtSectionHeader(title: title), const Divider(), ...rows],
    ));
  }

  Widget _buildTimeline(BuildContext context) {
    final eventos = context.watch<EstadoViewModel>().historial;
    return CtCard(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CtSectionHeader(title: 'Historial del Proceso'),
        const Divider(),
        if (eventos.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Sin historial', style: TextStyle(color: AppColors.textLight))),
        ...List.generate(eventos.length, (i) => _timelineItem(eventos[i], i == eventos.length - 1)),
      ],
    ));
  }

  Widget _timelineItem(SolicitudEvento e, bool isLast) {
    final color = AppColors.estadoColor(e.estadoNuevo);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withAlpha(25), border: Border.all(color: color, width: 2)),
            child: Icon(_iconEstado(e.estadoNuevo), size: 14, color: color),
          ),
              if (!isLast) Expanded(child: Container(width: 2, color: AppColors.borderLight)),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.estadoNuevoLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 2),
            Row(children: [
              Text(_formatDate(e.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
              if (e.responsable != 'Sistema') ...[
                const SizedBox(width: 8),
                Text('por ${e.responsable}', style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
              ],
            ]),
          ]),
        )),
      ]),
    );
  }

  Widget _buildNotas(BuildContext context, String solicitudId) {
    final vm = context.watch<EstadoViewModel>();
    return Column(children: [
      CtCard(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CtSectionHeader(title: 'Notas Internas'),
          Row(children: [
            Expanded(child: TextField(
              controller: _notaCtrl,
              maxLength: 500,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Agregar nota...', contentPadding: EdgeInsets.all(12), counterStyle: TextStyle(fontSize: 10)),
            )),
            const SizedBox(width: 8),
            IconButton.filled(
              icon: const Icon(Icons.send, size: 18),
              color: AppColors.primaryRed,
              onPressed: _notaCtrl.text.trim().isEmpty ? null : () {
                vm.agregarNota(solicitudId, _notaCtrl.text.trim());
                _notaCtrl.clear();
              },
            ),
          ]),
        ],
      )),
      ...vm.notas.map((n) => CtCard(
        margin: 4,
        child: Row(children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n.contenido, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 4),
              Text(_formatDate(n.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
            ],
          )),
          IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
              onPressed: () => vm.eliminarNota(n.id)),
        ]),
      )),
      if (vm.notas.isEmpty) const CtEmptyState(message: 'Sin notas internas', icon: Icons.note_add),
    ]);
  }

  Widget _buildDocs(BuildContext context, String id) {
    return CtCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentosScreen(solicitudId: id))),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: AppColors.primaryRed.withAlpha(20), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.description, color: AppColors.primaryRed),
        ),
        const SizedBox(width: 14),
        const Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Documentos adjuntos', style: TextStyle(fontWeight: FontWeight.w500)),
            Text('Ver y gestionar documentos', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
          ],
        )),
        const Icon(Icons.chevron_right, color: AppColors.textLight),
      ]),
    );
  }

  IconData _iconEstado(String e) {
    switch (e) {
      case 'borrador': return Icons.edit;
      case 'enviado': return Icons.send;
      case 'recibido_comite': return Icons.inbox;
      case 'en_comite': return Icons.how_to_vote;
      case 'en_evaluacion': return Icons.how_to_vote;
      case 'aprobado': return Icons.check_circle;
      case 'condicionado': return Icons.warning_amber;
      case 'rechazado': return Icons.cancel;
      case 'desembolsado': return Icons.account_balance;
      default: return Icons.circle;
    }
  }

  String _formatDate(String iso) {
    if (iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}
