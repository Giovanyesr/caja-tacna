import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/home_viewmodel.dart';
import '../../services/api_service.dart';
import '../../ui/theme/app_theme.dart';
import 'tarjeta_detalle_screen.dart';
import 'nueva_solicitud_screen.dart';

class CreditosScreen extends StatefulWidget {
  const CreditosScreen({super.key});

  @override
  State<CreditosScreen> createState() => _CreditosScreenState();
}

class _CreditosScreenState extends State<CreditosScreen> {
  List<Map<String, dynamic>> _solicitudes = [];
  bool _loadingSolicitudes = true;

  @override
  void initState() {
    super.initState();
    _loadSolicitudes();
  }

  Future<void> _loadSolicitudes() async {
    try {
      final api = context.read<SupabaseService>();
      final perfil = await api.getPerfil();
      final dni = perfil['dni'] as String?;
      if (dni != null && dni.isNotEmpty) {
        _solicitudes = await api.getSolicitudes(dni);
      }
    } catch (e) {
      debugPrint('Error al cargar solicitudes: $e');
    }
    if (mounted) setState(() => _loadingSolicitudes = false);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    return Stack(
      children: [
        SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (vm.tarjetas.isNotEmpty) ...[
            const Text('Tarjetas de Crédito', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...vm.tarjetas.map(_buildTarjeta),
          ] else
            const Center(child: Text('No tienes tarjetas de crédito')),
          const SizedBox(height: 24),
          const Text('Mis Solicitudes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_loadingSolicitudes)
            const Center(child: CircularProgressIndicator())
          else if (_solicitudes.isEmpty)
            const Text('No tienes solicitudes de crédito', style: TextStyle(color: Colors.grey))
          else
            ..._solicitudes.map(_buildSolicitud),
        ],
      ),
    ),
        Positioned(
          bottom: 16, right: 16,
          child: FloatingActionButton.extended(
            heroTag: 'nueva_solicitud',
            icon: const Icon(Icons.add),
            label: const Text('Nueva Solicitud'),
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const NuevaSolicitudScreen()),
              );
              if (result == true) _loadSolicitudes();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTarjeta(Map<String, dynamic> t) {
    final deuda = (t['saldo_deuda'] as num?)?.toDouble() ?? 0;
    final limite = (t['limite_credito'] as num?)?.toDouble() ?? 0;
    final disponible = limite - deuda;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => TarjetaDetalleScreen(tarjeta: t),
        )),
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(backgroundColor: Color(0x1A1976D2), child: Icon(Icons.credit_card, color: Color(0xFF1976D2))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tarjeta de Crédito', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('**** ${(t['numero_tarjeta'] as String? ?? '').substring(12)}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.accentBlue.withAlpha(26), borderRadius: BorderRadius.circular(4)),
                  child: const Text('VISA', style: TextStyle(color: AppColors.accentBlue, fontWeight: FontWeight.bold, fontSize: 10)),
                ),
              ],
            ),
            const Divider(height: 24),
            _row('Límite', 'S/ ${limite.toStringAsFixed(2)}'),
            const SizedBox(height: 6),
            _row('Deuda', 'S/ ${deuda.toStringAsFixed(2)}', AppColors.primaryRed),
            const SizedBox(height: 6),
            _row('Disponible', 'S/ ${disponible.toStringAsFixed(2)}', Colors.green.shade700),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: limite > 0 ? deuda / limite : 0,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(deuda / limite > 0.8 ? AppColors.primaryRed : Colors.green.shade500),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSolicitud(Map<String, dynamic> s) {
    final estado = s['estado'] as String? ?? '';
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(_estadoIcon(estado), color: _estadoColor(estado), size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('S/ ${(s['monto_solicitado'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${s['nombres'] ?? ''} ${s['apellidos'] ?? ''} - ${s['numero_expediente'] ?? 'Sin exp.'}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _estadoColor(estado).withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_estadoLabel(estado), style: TextStyle(fontSize: 11, color: _estadoColor(estado), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, [Color? valueColor]) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.grey)),
      Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: valueColor)),
    ]);
  }

  IconData _estadoIcon(String e) {
    switch (e) {
      case 'aprobado': case 'desembolsado': return Icons.check_circle;
      case 'rechazado': return Icons.cancel;
      case 'en_comite': case 'recibido_comite': return Icons.hourglass_top;
      default: return Icons.description;
    }
  }

  Color _estadoColor(String e) {
    switch (e) {
      case 'aprobado': case 'desembolsado': return Colors.green;
      case 'rechazado': return Colors.red;
      case 'en_comite': case 'recibido_comite': return Colors.orange;
      default: return Colors.grey;
    }
  }

  String _estadoLabel(String e) {
    switch (e) {
      case 'borrador': return 'Borrador';
      case 'pendiente_envio': return 'Pendiente';
      case 'enviado': return 'Enviado';
      case 'recibido_comite': return 'En Comité';
      case 'en_comite': return 'En Comité';
      case 'aprobado': return 'Aprobado';
      case 'condicionado': return 'Condicionado';
      case 'rechazado': return 'Rechazado';
      case 'desembolsado': return 'Desembolsado';
      default: return e;
    }
  }
}
