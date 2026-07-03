import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/supabase_service.dart';
import '../../config.dart';
import '../../widgets/status_badge.dart';
import '../../theme/app_theme.dart';

class SolicitudDetalleScreen extends StatefulWidget {
  final String id;
  const SolicitudDetalleScreen({super.key, required this.id});

  @override
  State<SolicitudDetalleScreen> createState() => _SolicitudDetalleScreenState();
}

class _SolicitudDetalleScreenState extends State<SolicitudDetalleScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<SupabaseService>();
      _data = await api.getSolicitudDetalle(widget.id);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  bool get _puedeDecidir {
    final est = _data?['estado']?.toString() ?? '';
    return est == 'recibido_comite' || est == 'en_evaluacion';
  }

  bool get _puedeDesembolsar {
    final est = _data?['estado']?.toString() ?? '';
    return est == 'aprobado';
  }

  Future<void> _decidir(String decision, {double? montoAprobado, String? observaciones}) async {
    setState(() => _sending = true);
    try {
      final api = context.read<SupabaseService>();
      final result = await api.registrarDecisionComite(
        widget.id, decision,
        montoAprobado: montoAprobado,
        observaciones: observaciones,
      );
      if (result['exito'] == true) {
        _data = await api.getSolicitudDetalle(widget.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Solicitud ${AppColors.estadoLabel(decision)}'), backgroundColor: AppColors.success),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['mensaje']?.toString() ?? 'Error'), backgroundColor: AppColors.danger),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _confirmarDecision(String decision) async {
    final obsCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    if (decision == 'condicionado') {
      final montoCtrl = TextEditingController();
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Condicionar Solicitud'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: montoCtrl,
                  decoration: const InputDecoration(labelText: 'Monto aprobado (S/)'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Ingrese el monto';
                    final m = double.tryParse(v);
                    if (m == null || m <= 0) return 'Monto inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: obsCtrl,
                  decoration: const InputDecoration(labelText: 'Observaciones (opcional)'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, {
                    'monto': double.tryParse(montoCtrl.text),
                    'obs': obsCtrl.text.isNotEmpty ? obsCtrl.text : null,
                  });
                }
              },
              child: const Text('Aprobar con descuento'),
            ),
          ],
        ),
      );
      if (result != null) {
        await _decidir(decision, montoAprobado: result['monto'] as double?, observaciones: result['obs'] as String?);
      }
    } else {
      final confirm = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${decision == 'aprobado' ? 'Aprobar' : 'Rechazar'} Solicitud'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('¿Está seguro de ${decision == 'aprobado' ? 'aprobar' : 'rechazar'} esta solicitud?'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: obsCtrl,
                  decoration: const InputDecoration(labelText: 'Observaciones (opcional)'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, {'obs': obsCtrl.text.isNotEmpty ? obsCtrl.text : null}),
              style: ElevatedButton.styleFrom(
                backgroundColor: decision == 'aprobado' ? AppColors.success : AppColors.danger,
              ),
              child: Text(decision == 'aprobado' ? 'Aprobar' : 'Rechazar'),
            ),
          ],
        ),
      );
      if (confirm != null) {
        await _decidir(decision, observaciones: confirm['obs'] as String?);
      }
    }
  }

  Future<void> _showDesembolsoDialog() async {
    final montoCtrl = TextEditingController(text: (_data!['monto_solicitado'] as num?)?.toStringAsFixed(2) ?? '');
    final fechaCtrl = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    int diaPago = 5;
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Registrar Desembolso'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: montoCtrl,
                  decoration: const InputDecoration(labelText: 'Monto a desembolsar (S/)'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Ingrese el monto';
                    final m = double.tryParse(v);
                    if (m == null || m <= 0) return 'Monto inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: fechaCtrl,
                  decoration: const InputDecoration(labelText: 'Fecha de desembolso (YYYY-MM-DD)'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Ingrese la fecha';
                    try { DateFormat('yyyy-MM-dd').parseStrict(v); } catch (_) { return 'Formato inválido'; }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  decoration: const InputDecoration(labelText: 'Día de pago'),
                  initialValue: diaPago,
                  items: [1, 2, 3, 5, 10, 15, 20, 25, 28].map((d) =>
                    DropdownMenuItem(value: d, child: Text('Día $d de cada mes')),
                  ).toList(),
                  onChanged: (v) => diaPago = v!,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, {
                  'monto': double.parse(montoCtrl.text),
                  'fecha': fechaCtrl.text,
                  'dia_pago': diaPago,
                });
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Desembolsar'),
          ),
        ],
      ),
    );

    if (result == null) return;

    setState(() => _sending = true);
    try {
      final api = context.read<SupabaseService>();
      final r = await api.registrarDesembolso(
        widget.id,
        result['monto'] as double,
        result['fecha'] as String,
        result['dia_pago'] as int,
      );
      if (r['exito'] == true) {
        _data = await api.getSolicitudDetalle(widget.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Desembolso registrado exitosamente'), backgroundColor: AppColors.success),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(r['mensaje']?.toString() ?? 'Error'), backgroundColor: AppColors.danger),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de Solicitud')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _data == null
              ? const Center(child: Text('No encontrada'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text('${_data!['nombres'] ?? ''} ${_data!['apellidos'] ?? ''}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                        StatusBadge(status: _data!['estado']?.toString() ?? ''),
                      ]),
                      const SizedBox(height: 16),
                      _buildSection('Información General', [
                        _buildField('Expediente', _data!['numero_expediente']?.toString()),
                        _buildField('Documento', _data!['documento']?.toString()),
                        _buildField('Teléfono', _data!['telefono']?.toString()),
                        _buildField('Correo', _data!['correo']?.toString()),
                        _buildField('Destino', _data!['destino_credito']?.toString()),
                      ]),
                      const SizedBox(height: 16),
                      _buildSection('Detalle Financiero', [
                        _buildField('Monto Solicitado', 'S/ ${( _data!['monto_solicitado'] as num?)?.toStringAsFixed(2)}'),
                        _buildField('Plazo', '${_data!['plazo_meses']} meses'),
                        _buildField('TEM', '${_data!['tasa_mensual']}%'),
                        _buildField('Cuota Estimada', 'S/ ${( _data!['cuota_estimada'] as num?)?.toStringAsFixed(2)}'),
                        _buildField('Total a Pagar', 'S/ ${( _data!['total_pagar'] as num?)?.toStringAsFixed(2)}'),
                        _buildField('Costo Financiero', 'S/ ${( _data!['costo_financiero'] as num?)?.toStringAsFixed(2)}'),
                      ]),
                      if (_puedeDesembolsar) ...[
                        const SizedBox(height: 16),
                        _buildSection('Desembolso', [
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity, height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _sending ? null : _showDesembolsoDialog,
                              icon: const Icon(Icons.account_balance, size: 20),
                              label: Text(_sending ? 'Procesando...' : 'Registrar Desembolso'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                            ),
                          ),
                          if (_sending) ...[const SizedBox(height: 12), const Center(child: CircularProgressIndicator())],
                        ]),
                      ],
                      if (_puedeDecidir) ...[
                        const SizedBox(height: 16),
                        _buildSection('Decisión del Comité', [
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _sending ? null : () => _confirmarDecision('aprobado'),
                                  icon: const Icon(Icons.check_circle, size: 20),
                                  label: const Text('Aprobar'),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _sending ? null : () => _confirmarDecision('condicionado'),
                                  icon: const Icon(Icons.swap_horiz, size: 20),
                                  label: const Text('Condicionar'),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _sending ? null : () => _confirmarDecision('rechazado'),
                                  icon: const Icon(Icons.cancel, size: 20),
                                  label: const Text('Rechazar'),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                                ),
                              ),
                            ],
                          ),
                          if (_sending) ...[const SizedBox(height: 12), const Center(child: CircularProgressIndicator())],
                        ]),
                      ],
                      if (_data!['solicitudes_documentos'] != null && (_data!['solicitudes_documentos'] as List).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSection('Documentos (${(_data!['solicitudes_documentos'] as List).length})', (_data!['solicitudes_documentos'] as List).map((d) {
                          final doc = d as Map<String, dynamic>;
                          final storagePath = doc['storage_path']?.toString() ?? '';
                          final storageUrl = storagePath.isNotEmpty
                              ? '${AppConfig.supabaseUrl}/storage/v1/object/public/documentos-solicitudes/$storagePath'
                              : null;
                          return ListTile(
                            dense: true,
                            leading: Icon(storageUrl != null ? Icons.image : Icons.description, size: 20, color: AppColors.info),
                            title: Text(_tipoLabel(doc['tipo_documento']?.toString() ?? ''), style: const TextStyle(fontSize: 13)),
                            subtitle: Text(doc['nombre_original']?.toString() ?? '', style: const TextStyle(fontSize: 11)),
                            trailing: storageUrl != null
                                ? const Icon(Icons.open_in_new, size: 16, color: AppColors.info)
                                : null,
                            onTap: storageUrl != null ? () => launchUrl(Uri.parse(storageUrl), mode: LaunchMode.externalApplication) : null,
                          );
                        }).toList()),
                      ],
                      if (_data!['solicitudes_historial'] != null && (_data!['solicitudes_historial'] as List).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSection('Historial', (_data!['solicitudes_historial'] as List).map((h) {
                          final hist = h as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            title: Text('${hist['estado_anterior'] ?? ''} → ${hist['estado_nuevo'] ?? ''}', style: const TextStyle(fontSize: 13)),
                            subtitle: Text(hist['observaciones']?.toString() ?? '', style: const TextStyle(fontSize: 12)),
                            trailing: Text(hist['created_at']?.toString().substring(0, 16) ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          );
                        }).toList()),
                      ],
                    ],
                  ),
                ),
    );
  }

  String _tipoLabel(String tipo) {
    const labels = {
      'dni_anverso': 'DNI Anverso',
      'dni_reverso': 'DNI Reverso',
      'foto_negocio': 'Foto del Negocio',
      'foto_asesor_cliente': 'Foto Asesor-Cliente',
      'ruc': 'RUC',
      'recibo_servicios': 'Recibo de Servicios',
      'contrato_arriendo': 'Contrato de Arriendo',
      'firma_cliente': 'Firma del Cliente',
      'otro': 'Otro',
    };
    return labels[tipo] ?? tipo;
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value ?? '-', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }
}
