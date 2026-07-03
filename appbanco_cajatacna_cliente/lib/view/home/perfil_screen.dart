import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../viewmodel/theme_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Map<String, dynamic>? _perfil;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPerfil();
  }

  Future<void> _loadPerfil() async {
    try {
      final api = context.read<SupabaseService>();
      final perfil = await api.getPerfil();
      if (mounted) setState(() { _perfil = perfil; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text('Error: $_error'));

    final p = _perfil!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primaryRed,
            child: Icon(Icons.person, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text('${p['nombres'] ?? ''} ${p['apellidos'] ?? ''}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _item('DNI', p['dni']?.toString() ?? '-'),
          _item('Correo', p['email'] ?? '-'),
          _item('Tipo de negocio', p['tipo_negocio'] ?? '-'),
          _item('Antigüedad negocio', '${p['antiguedad_negocio'] ?? 0} años'),
          _item('Zona', _zonaTexto(p['zona_negocio'] as String?)),
          _item('Estado', _estadoTexto(p['estado_cliente'] as String?)),
          const Divider(height: 32),
          Row(
            children: [
              const Text('Modo oscuro', style: TextStyle(fontSize: 16)),
              const Spacer(),
              Switch(
                value: context.watch<ThemeViewModel>().isDark,
                onChanged: (_) => context.read<ThemeViewModel>().toggle(),
                activeThumbColor: AppColors.primaryRed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  String _zonaTexto(String? z) {
    switch (z) {
      case 'urbano': return 'Urbano';
      case 'periurbano': return 'Periurbano';
      case 'rural': return 'Rural';
      default: return '-';
    }
  }

  String _estadoTexto(String? e) {
    switch (e) {
      case 'prospecto': return 'Prospecto';
      case 'activo': return 'Cliente Activo';
      case 'moroso': return 'Moroso';
      case 'castigado': return 'Castigado';
      case 'retirado': return 'Retirado';
      default: return '-';
    }
  }
}
