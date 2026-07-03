import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/home_viewmodel.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../../services/api_service.dart';
import '../../ui/theme/app_theme.dart';
import 'cuentas_screen.dart';
import 'creditos_screen.dart';
import 'perfil_screen.dart';
import 'transferencias_screen.dart';
import 'pago_servicios_screen.dart';
import 'tipo_cambio_screen.dart';
import 'simulador_credito_screen.dart';
import 'agencias_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  SupabaseService? _supabaseService;

  static const _titulos = ['Inicio', 'Cuentas', 'Créditos', 'Perfil'];

  @override
  void initState() {
    super.initState();
    _supabaseService = context.read<SupabaseService>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<HomeViewModel>();
      vm.loadDashboard();
      _setupRealtime();
    });
  }

  void _setupRealtime() {
    final auth = context.read<AuthViewModel>();
    final dni = auth.dni;
    if (dni == null) return;
    _supabaseService?.listenSolicitudes(dni, (payload) {
      final estado = payload['estado'] as String? ?? 'actualizado';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Solicitud de crédito $estado'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  @override
  void dispose() {
    _supabaseService?.unsubscribeSolicitudes();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('img/logo_cajatacna.png', height: 28, fit: BoxFit.contain),
            const SizedBox(width: 10),
            Text(_titulos[_selectedIndex]),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthViewModel>().resetState();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: _buildBody(homeViewModel),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryRed,
        onTap: (index) {
          setState(() { _selectedIndex = index; });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.account_tree), label: "Cuentas"),
          BottomNavigationBarItem(icon: Icon(Icons.monetization_on), label: "Créditos"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }

  Widget _buildBody(HomeViewModel vm) {
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(vm.error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.read<HomeViewModel>().loadDashboard(), child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }
    switch (_selectedIndex) {
      case 0:
        return _buildInicio(vm);
      case 1:
        return const CuentasScreen();
      case 2:
        return const CreditosScreen();
      case 3:
        return const PerfilScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInicio(HomeViewModel vm) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Hola, ${vm.clientName}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildCard("Cuenta de Ahorros", "Saldo disponible", vm.savingsBalance, Icons.account_balance_wallet, Colors.green.shade700),
          const SizedBox(height: 16),
          _buildCard("Tarjeta de Crédito", "Monto pendiente", vm.creditCardDebt, Icons.credit_card, AppColors.primaryRed),
          const SizedBox(height: 24),
          const Text('Acciones rápidas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAccion(Icons.swap_horiz, 'Transferir', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferenciasScreen())))),
              const SizedBox(width: 12),
              Expanded(child: _buildAccion(Icons.payments, 'Pagar Servicio', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PagoServiciosScreen())))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAccion(Icons.currency_exchange, 'Tipo de Cambio', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TipoCambioScreen())))),
              const SizedBox(width: 12),
              Expanded(child: _buildAccion(Icons.monetization_on, 'Adelanto Sueldo', _buildAdelantoSueldo)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAccion(Icons.calculate, 'Simular Crédito', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SimuladorCreditoScreen())))),
              const SizedBox(width: 12),
              Expanded(child: _buildAccion(Icons.location_on, 'Agencias', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgenciasScreen())))),
            ],
          ),
          if (vm.ultimasTransferencias.isNotEmpty || vm.ultimosPagos.isNotEmpty || vm.ultimosDesembolsos.isNotEmpty) ...[
            const Text('Últimos movimientos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...vm.ultimosDesembolsos.take(3).map((d) => Card(
              child: ListTile(
                leading: const Icon(Icons.account_balance, size: 20, color: Colors.green),
                title: const Text('Desembolso de crédito', style: TextStyle(fontSize: 13)),
                subtitle: Text('S/ ${(d['monto'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Text('${d['cuotas'] ?? ''} cuotas', style: const TextStyle(fontSize: 11, color: Colors.green)),
                dense: true,
              ),
            )),
            ...vm.ultimasTransferencias.take(3).map((t) => Card(
              child: ListTile(
                leading: Icon(t['tipo'] == 'recibida' ? Icons.arrow_downward : Icons.arrow_upward,
                    color: t['tipo'] == 'recibida' ? Colors.green : Colors.red, size: 20),
                title: Text(t['tipo'] == 'recibida' ? 'Transferencia recibida' : 'Transferencia enviada',
                    style: const TextStyle(fontSize: 13)),
                subtitle: Text('S/ ${(t['monto'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Text(t['estado']?.toString() ?? '', style: const TextStyle(fontSize: 11, color: Colors.orange)),
                dense: true,
              ),
            )),
            ...vm.ultimosPagos.take(3).map((p) => Card(
              child: ListTile(
                leading: const Icon(Icons.receipt, size: 20, color: Colors.blue),
                title: Text('Pago: ${p['servicio']?.toString() ?? ''}', style: const TextStyle(fontSize: 13)),
                subtitle: Text('S/ ${(p['monto'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Text(p['estado']?.toString() ?? '', style: const TextStyle(fontSize: 11, color: Colors.green)),
                dense: true,
              ),
            )),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildAccion(IconData icon, String label, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, size: 32, color: AppColors.primaryRed),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  void _buildAdelantoSueldo() {
    final cuentas = context.read<HomeViewModel>().cuentas;
    if (cuentas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No tienes cuentas disponibles')));
      return;
    }
    final cuentaId = cuentas[0]['id'] as String? ?? '';
    final montoCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adelanto de Sueldo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Monto máximo: S/ 5,000', style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: montoCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monto S/', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final monto = double.tryParse(montoCtrl.text);
              if (monto == null || monto <= 0 || monto > 5000) return;
              Navigator.pop(ctx);
              final scaffold = ScaffoldMessenger.of(context);
              try {
                final r = await context.read<SupabaseService>().solicitarAdelantoSueldo(monto, cuentaId);
                if (r['success'] == true) {
                  scaffold.showSnackBar(const SnackBar(content: Text('Solicitud enviada'), backgroundColor: Colors.green));
                }
              } catch (_) {}
            },
            child: const Text('Solicitar'),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String title, String subtitle, double amount, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withAlpha(26), child: Icon(icon, color: color)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Text("S/ ${amount.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
          ],
        ),
      ),
    );
  }
}
