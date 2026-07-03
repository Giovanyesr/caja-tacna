import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'services/supabase_service.dart';
import 'ui/theme/app_theme.dart';
import 'viewmodel/auth_oficial_viewmodel.dart';
import 'viewmodel/cartera_viewmodel.dart';
import 'viewmodel/ficha_viewmodel.dart';
import 'viewmodel/cliente_viewmodel.dart';
import 'viewmodel/dashboard_viewmodel.dart';
import 'viewmodel/ruta_viewmodel.dart';
import 'viewmodel/campana_viewmodel.dart';
import 'viewmodel/pre_evaluacion_viewmodel.dart';
import 'viewmodel/solicitud_viewmodel.dart';
import 'viewmodel/documento_viewmodel.dart';
import 'viewmodel/buro_viewmodel.dart';
import 'viewmodel/transmision_viewmodel.dart';
import 'viewmodel/estado_viewmodel.dart';
import 'viewmodel/cobranza_viewmodel.dart';
import 'viewmodel/supervision_viewmodel.dart';
import 'navigation/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );
  final supabaseService = SupabaseService(Supabase.instance.client);
  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: supabaseService),
        ChangeNotifierProvider(create: (_) => AuthOficialViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => CarteraViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => FichaViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => ClienteViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => DashboardViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => RutaViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => CampanaViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => PreEvaluacionViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => SolicitudViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => DocumentoViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => BuroViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => TransmisionViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => EstadoViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => CobranzaViewModel(supabaseService)),
        ChangeNotifierProvider(create: (_) => SupervisionViewModel(supabaseService)),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caja Tacna - Fuerza de Ventas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.login,
      routes: AppRoutes.routes,
    );
  }
}
