import 'package:flutter/material.dart';
import '../view/auth/login_oficial_screen.dart';
import '../view/home/main_shell_screen.dart';
import '../view/m5/solicitud_wizard_screen.dart';
import '../view/m5/simulador_screen.dart';
import '../view/m5/solicitud_list_screen.dart';
import '../view/m6/documentos_screen.dart';
import '../view/m7/buro_consulta_screen.dart';
import '../view/m7/listas_verificacion_screen.dart';

class AppRoutes {
  static const String login = '/';
  static const String home = '/home';
  static const String solicitudWizard = '/solicitud/wizard';
  static const String simulador = '/solicitud/simulador';
  static const String solicitudes = '/solicitud/list';

  static Map<String, WidgetBuilder> get routes {
    return {
      login: (context) => const LoginOficialScreen(),
      home: (context) => const MainShellScreen(),
      solicitudWizard: (context) => const SolicitudWizardScreen(),
      simulador: (context) => const SimuladorScreen(),
      solicitudes: (context) => const SolicitudListScreen(),
      '/solicitud/documentos': (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map;
        return DocumentosScreen(solicitudId: args['solicitud_id'] as String);
      },
      '/m7/buro': (context) => const BuroConsultaScreen(),
      '/m7/listas': (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map;
        return ListasVerificacionScreen(
          documento: args['documento'] as String,
          nombreCliente: args['nombre'] as String?,
        );
      },
    };
  }
}
