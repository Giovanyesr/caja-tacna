import 'package:flutter/material.dart';
import '../view/auth/login_screen.dart';
import '../view/home/dashboard_screen.dart';

class AppRoutes {
  static const String login = '/';
  static const String home = '/home';

  static Map<String, WidgetBuilder> get routes {
    return {
      login: (context) => const LoginScreen(),
      home: (context) => const DashboardScreen(),
    };
  }
}
