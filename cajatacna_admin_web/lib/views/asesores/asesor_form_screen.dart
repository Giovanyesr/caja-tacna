import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/asesores_viewmodel.dart';
import '../../theme/app_theme.dart';

class AsesorFormScreen extends StatefulWidget {
  final Map<String, dynamic>? asesor;
  const AsesorFormScreen({super.key, this.asesor});

  bool get isEdit => asesor != null;

  @override
  State<AsesorFormScreen> createState() => _AsesorFormScreenState();
}

class _AsesorFormScreenState extends State<AsesorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _codigoCtrl = TextEditingController();
  String? _agenciaId;
  String _rol = 'asesor';
  String _especialidad = 'microempresa';

  @override
  void initState() {
    super.initState();
    final a = widget.asesor;
    if (a != null) {
      _emailCtrl.text = a['email']?.toString() ?? '';
      _codigoCtrl.text = a['codigo']?.toString() ?? '';
      _agenciaId = a['agencia_id']?.toString();
      _rol = a['rol']?.toString() ?? 'asesor';
      _especialidad = a['especialidad']?.toString() ?? 'microempresa';
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AsesoresViewModel>().loadAgencias();
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _codigoCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<AsesoresViewModel>();
    Map<String, dynamic> result;

    if (widget.isEdit) {
      result = await vm.actualizarAsesor(widget.asesor!['user_id'] as String, {
        'codigo_asesor': _codigoCtrl.text,
        'agencia_id': _agenciaId,
        'rol': _rol,
        'especialidad': _especialidad,
      });
    } else {
      result = await vm.crearAsesor(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        codigo: _codigoCtrl.text,
        agenciaId: _agenciaId!,
        rol: _rol,
        especialidad: _especialidad,
      );
    }

    if (!mounted) return;
    if (result['exito'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isEdit ? 'Asesor actualizado' : 'Asesor creado'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['mensaje']?.toString() ?? 'Error'), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AsesoresViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? 'Editar Asesor' : 'Nuevo Asesor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isEdit) ...[
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Correo electrónico'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Requerido';
                    if (!v.contains('@')) return 'Correo inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Requerido';
                    if (v.length < 6) return 'Mínimo 6 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _codigoCtrl,
                decoration: const InputDecoration(labelText: 'Código de asesor'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Agencia'),
                value: _agenciaId,
                items: vm.agencias.map((a) => DropdownMenuItem(
                  value: a['id']?.toString(),
                  child: Text(a['nombre']?.toString() ?? ''),
                )).toList(),
                onChanged: (v) => setState(() => _agenciaId = v),
                validator: (v) => v == null ? 'Seleccione agencia' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Rol'),
                value: _rol,
                items: [
                  const DropdownMenuItem(value: 'asesor', child: Text('Asesor')),
                  const DropdownMenuItem(value: 'supervisor', child: Text('Supervisor')),
                  const DropdownMenuItem(value: 'administrador', child: Text('Administrador')),
                ],
                onChanged: (v) => setState(() => _rol = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Especialidad'),
                value: _especialidad,
                items: [
                  const DropdownMenuItem(value: 'microempresa', child: Text('Microempresa')),
                  const DropdownMenuItem(value: 'pequena_empresa', child: Text('Pequeña Empresa')),
                  const DropdownMenuItem(value: 'agropecuario', child: Text('Agropecuario')),
                  const DropdownMenuItem(value: 'consumo', child: Text('Consumo')),
                  const DropdownMenuItem(value: 'hipotecario', child: Text('Hipotecario')),
                ],
                onChanged: (v) => setState(() => _especialidad = v!),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: vm.saving ? null : _save,
                  icon: vm.saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save),
                  label: Text(vm.saving ? 'Guardando...' : (widget.isEdit ? 'Actualizar Asesor' : 'Crear Asesor')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
