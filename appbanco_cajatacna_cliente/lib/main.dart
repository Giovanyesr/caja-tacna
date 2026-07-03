import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'services/api_service.dart';
import 'ui/theme/app_theme.dart';
import 'viewmodel/auth_viewmodel.dart';
import 'viewmodel/home_viewmodel.dart';
import 'viewmodel/theme_viewmodel.dart';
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
        ChangeNotifierProvider(create: (_) => AuthViewModel(supabaseService)),
        ChangeNotifierProxyProvider<AuthViewModel, HomeViewModel>(
          create: (_) => HomeViewModel(supabaseService),
          update: (_, auth, _) => HomeViewModel(auth.api),
        ),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeVm = context.watch<ThemeViewModel>();
    return MaterialApp(
      title: 'Caja Tacna Clientes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeVm.themeMode,
      initialRoute: AppRoutes.login,
      routes: AppRoutes.routes,
    );
  }
}
