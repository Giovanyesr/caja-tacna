import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'services/supabase_service.dart';
import 'services/auth_service.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'viewmodels/solicitudes_viewmodel.dart';
import 'viewmodels/clientes_viewmodel.dart';
import 'viewmodels/asesores_viewmodel.dart';
import 'viewmodels/cartera_viewmodel.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );

  final client = Supabase.instance.client;
  final supabaseService = SupabaseService(client);
  final authService = AuthService(client);

  runApp(
    MultiProvider(
      providers: [
        Provider<SupabaseService>.value(value: supabaseService),
        ChangeNotifierProvider<AuthService>.value(value: authService),
        ChangeNotifierProvider<DashboardViewModel>(create: (_) => DashboardViewModel(supabaseService)),
        ChangeNotifierProvider<SolicitudesViewModel>(create: (_) => SolicitudesViewModel(supabaseService)),
        ChangeNotifierProvider<ClientesViewModel>(create: (_) => ClientesViewModel(supabaseService)),
        ChangeNotifierProvider<AsesoresViewModel>(create: (_) => AsesoresViewModel(supabaseService)),
        ChangeNotifierProvider<CarteraViewModel>(create: (_) => CarteraViewModel(supabaseService)),
      ],
      child: const AdminApp(),
    ),
  );
}
