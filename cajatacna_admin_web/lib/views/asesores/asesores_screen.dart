import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/asesores_viewmodel.dart';
import '../../widgets/status_badge.dart';
import '../../theme/app_theme.dart';
import 'asesor_detalle_screen.dart';
import 'asesor_form_screen.dart';

class AsesoresScreen extends StatefulWidget {
  const AsesoresScreen({super.key});

  @override
  State<AsesoresScreen> createState() => _AsesoresScreenState();
}

class _AsesoresScreenState extends State<AsesoresScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AsesoresViewModel>().loadAsesores();
    });
  }

  Future<void> _crearAsesor() async {
    final result = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AsesorFormScreen()));
    if (result == true) {
      context.read<AsesoresViewModel>().loadAsesores();
    }
  }

  Future<void> _editarAsesor(Map<String, dynamic> item) async {
    final result = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AsesorFormScreen(asesor: item)));
    if (result == true) {
      context.read<AsesoresViewModel>().loadAsesores();
    }
  }

  Future<void> _toggleActivo(Map<String, dynamic> item) async {
    final vm = context.read<AsesoresViewModel>();
    final activo = item['activo'] == true;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(activo ? 'Desactivar Asesor' : 'Activar Asesor'),
        content: Text(activo
          ? '¿Está seguro de desactivar a ${item['nombres'] ?? item['codigo']}?'
          : '¿Está seguro de activar a ${item['nombres'] ?? item['codigo']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: activo ? AppColors.danger : AppColors.success),
            child: Text(activo ? 'Desactivar' : 'Activar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await vm.actualizarAsesor(item['user_id'] as String, {'activo': !activo});
    }
  }

  Future<void> _resetPassword(Map<String, dynamic> item) async {
    final pwdCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resetear Contraseña'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: pwdCtrl,
            decoration: const InputDecoration(labelText: 'Nueva contraseña'),
            obscureText: true,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Requerido';
              if (v.length < 6) return 'Mínimo 6 caracteres';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, pwdCtrl.text);
            },
            child: const Text('Resetear'),
          ),
        ],
      ),
    );
    if (result != null) {
      final vm = context.read<AsesoresViewModel>();
      final r = await vm.resetPassword(item['user_id'] as String, result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(r['exito'] == true ? 'Contraseña actualizada' : (r['mensaje']?.toString() ?? 'Error')),
            backgroundColor: r['exito'] == true ? AppColors.success : AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AsesoresViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asesores'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => vm.loadAsesores(), tooltip: 'Recargar'),
          IconButton(icon: const Icon(Icons.person_add), onPressed: _crearAsesor, tooltip: 'Nuevo Asesor'),
        ],
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(vm.error!, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () => vm.loadAsesores(), child: const Text('Reintentar')),
                    ],
                  ),
                )
              : vm.items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Sin asesores registrados', style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _crearAsesor,
                            icon: const Icon(Icons.person_add),
                            label: const Text('Crear primer asesor'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: vm.items.length,
                      itemBuilder: (context, index) {
                        final item = vm.items[index] as Map<String, dynamic>;
                        final pctVisitas = item['visitas_mes_actual'] != null && item['meta_visitas_mes'] != null && (item['meta_visitas_mes'] as num) > 0
                            ? ((item['visitas_mes_actual'] as num) / (item['meta_visitas_mes'] as num) * 100).toStringAsFixed(0)
                            : '0';
                        final pctCreditos = item['creditos_mes_actual'] != null && item['meta_creditos_mes'] != null && (item['meta_creditos_mes'] as num) > 0
                            ? ((item['creditos_mes_actual'] as num) / (item['meta_creditos_mes'] as num) * 100).toStringAsFixed(0)
                            : '0';
                        return Card(
                          child: InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => AsesorDetalleScreen(
                                userId: item['user_id'] as String? ?? '',
                                nombre: item['nombres']?.toString() ?? item['codigo']?.toString() ?? '',
                              ),
                            )),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    CircleAvatar(child: Text((item['nombres']?.toString() ?? '?')[0])),
                                    const SizedBox(width: 12),
                                    Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['nombres']?.toString() ?? item['codigo']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                                        Text('${item['codigo'] ?? ''} | ${item['agencia_nombre'] ?? ''}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                      ],
                                    )),
                                    StatusBadge(status: item['activo'] == true ? 'activo' : 'inactivo', fontSize: 10),
                                  ]),
                                  const Divider(),
                                  Row(
                                    children: [
                                      _metric('${item['desembolsados_mes'] ?? 0}', 'Desembolsos', AppColors.success),
                                      _metric('${item['pendientes'] ?? 0}', 'Pendientes', AppColors.warning),
                                      _metric('$pctVisitas%', 'Visitas', AppColors.info),
                                      _metric('$pctCreditos%', 'Metas créditos', AppColors.accent),
                                    ],
                                  ),
                                  const Divider(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        onPressed: () => _editarAsesor(item),
                                        tooltip: 'Editar',
                                        color: AppColors.info,
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.lock_reset, size: 18),
                                        onPressed: () => _resetPassword(item),
                                        tooltip: 'Resetear contraseña',
                                        color: Colors.orange,
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.toggle_on, size: 18, color: item['activo'] == true ? AppColors.success : Colors.grey),
                                        onPressed: () => _toggleActivo(item),
                                        tooltip: item['activo'] == true ? 'Desactivar' : 'Activar',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }

  Widget _metric(String value, String label, Color color) {
    return Expanded(child: Column(children: [
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]));
  }
}
