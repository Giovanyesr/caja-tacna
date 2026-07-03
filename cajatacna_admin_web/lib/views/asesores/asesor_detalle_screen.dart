import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class AsesorDetalleScreen extends StatefulWidget {
  final String userId;
  final String nombre;
  const AsesorDetalleScreen({super.key, required this.userId, required this.nombre});

  @override
  State<AsesorDetalleScreen> createState() => _AsesorDetalleScreenState();
}

class _AsesorDetalleScreenState extends State<AsesorDetalleScreen> {
  Map<String, dynamic>? _asesor;
  List<Map<String, dynamic>> _solicitudes = [];
  bool _loading = true;
  bool _saving = false;

  final _metaVisitasCtrl = TextEditingController();
  final _metaCreditosCtrl = TextEditingController();
  final _metaMontoCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _metaVisitasCtrl.dispose();
    _metaCreditosCtrl.dispose();
    _metaMontoCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final api = context.read<SupabaseService>();
      final result = await api.getAllAsesores();
      final items = result['items'] as List<dynamic>? ?? [];
      _asesor = items.cast<Map<String, dynamic>>().firstWhere(
        (a) => a['user_id'] == widget.userId,
        orElse: () => <String, dynamic>{},
      );
      if (_asesor!.isNotEmpty) {
        _metaVisitasCtrl.text = '${_asesor!['meta_visitas_mes'] ?? 80}';
        _metaCreditosCtrl.text = '${_asesor!['meta_creditos_mes'] ?? 25}';
        _metaMontoCtrl.text = '${_asesor!['meta_monto_mes'] ?? 150000}';
        final sols = await api.getAllSolicitudes(limite: 500, offset: 0);
        final allItems = sols['items'] as List<dynamic>? ?? [];
        _solicitudes = allItems.cast<Map<String, dynamic>>()
            .where((s) => s['asesor_id'] == widget.userId)
            .toList();
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveMetas() async {
    final visitas = int.tryParse(_metaVisitasCtrl.text);
    final creditos = int.tryParse(_metaCreditosCtrl.text);
    final monto = double.tryParse(_metaMontoCtrl.text);
    if (visitas == null || creditos == null || monto == null) return;

    setState(() => _saving = true);
    try {
      final api = context.read<SupabaseService>();
      await api.client.from('asesores_negocio').update({
        'meta_visitas_mes': visitas,
        'meta_creditos_mes': creditos,
        'meta_monto_mes': monto,
      }).eq('user_id', widget.userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Metas actualizadas'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombre)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _asesor == null || _asesor!.isEmpty
              ? const Center(child: Text('Asesor no encontrado'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(),
                      const SizedBox(height: 16),
                      _buildMetasCard(),
                      const SizedBox(height: 16),
                      _buildSolicitudesCard(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Información del Asesor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            _field('Código', _asesor!['codigo']?.toString()),
            _field('Nombre', widget.nombre),
            _field('Agencia', _asesor!['agencia_nombre']?.toString()),
            _field('Especialidad', _asesor!['especialidad']?.toString()),
            _field('Rol', _asesor!['rol']?.toString()),
            _field('Activo', _asesor!['activo'] == true ? 'Sí' : 'No'),
            const Divider(),
            _field('Visitas del Mes', '${_asesor!['visitas_mes_actual'] ?? 0} / ${_asesor!['meta_visitas_mes'] ?? 80}'),
            _field('Créditos del Mes', '${_asesor!['creditos_mes_actual'] ?? 0} / ${_asesor!['meta_creditos_mes'] ?? 25}'),
            _field('Monto del Mes', 'S/ ${(_asesor!['monto_mes_actual'] as num?)?.toStringAsFixed(2) ?? '0'} / S/ ${(_asesor!['meta_monto_mes'] as num?)?.toStringAsFixed(2) ?? '0'}'),
          ],
        ),
      ),
    );
  }

  Widget _buildMetasCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Configurar Metas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            TextField(controller: _metaVisitasCtrl, decoration: const InputDecoration(labelText: 'Meta visitas/mes'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            TextField(controller: _metaCreditosCtrl, decoration: const InputDecoration(labelText: 'Meta créditos/mes'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            TextField(controller: _metaMontoCtrl, decoration: const InputDecoration(labelText: 'Meta monto/mes (S/)'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _saveMetas,
                icon: _saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_saving ? 'Guardando...' : 'Guardar Metas'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSolicitudesCard() {
    if (_solicitudes.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Solicitudes (${_solicitudes.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ..._solicitudes.take(10).map((s) => ListTile(
              dense: true,
              title: Text(s['numero_expediente']?.toString() ?? '', style: const TextStyle(fontSize: 13)),
              subtitle: Text('S/ ${(s['monto_solicitado'] as num?)?.toStringAsFixed(2) ?? '0'}', style: const TextStyle(fontSize: 11)),
              trailing: Text(s['estado']?.toString() ?? '', style: TextStyle(fontSize: 11, color: AppColors.statusColor(s['estado']?.toString() ?? ''))),
            )),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value ?? '-', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
      ]),
    );
  }
}
