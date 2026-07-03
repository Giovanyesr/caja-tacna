import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'views/login/login_screen.dart';
import 'views/dashboard/dashboard_screen.dart';
import 'views/solicitudes/solicitudes_screen.dart';
import 'views/clientes/clientes_screen.dart';
import 'views/asesores/asesores_screen.dart';
import 'views/cartera/cartera_screen.dart';
import 'views/reportes/reportes_screen.dart';
import 'views/configuracion/configuracion_screen.dart';
import 'widgets/sidebar.dart';
import 'theme/app_theme.dart';

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  int _selectedIndex = 0;

  final _screens = <Widget>[
    const DashboardScreen(),
    const SolicitudesScreen(),
    const ClientesScreen(),
    const AsesoresScreen(),
    const CarteraScreen(),
    const ReportesScreen(),
    const ConfiguracionScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthService>().tryRestoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return MaterialApp(
      title: 'Admin Caja Tacna',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: auth.loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : !auth.isLoggedIn
              ? const LoginScreen()
              : _buildMainScaffold(auth),
    );
  }

  Widget _buildMainScaffold(AuthService auth) {
    return Scaffold(
      body: Row(
        children: [
          Sidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: (i) => setState(() => _selectedIndex = i),
            onLogout: () => auth.logout(),
            userName: auth.user?.email ?? 'Administrador',
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _screens,
            ),
          ),
        ],
      ),
    );
  }
}
