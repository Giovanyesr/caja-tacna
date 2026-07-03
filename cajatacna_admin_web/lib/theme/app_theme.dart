import 'package:flutter/material.dart';

class AppColors {
  static const primaryRed = Color(0xFFC62828);
  static const primaryDark = Color(0xFFB71C1C);
  static const primaryLight = Color(0xFFEF5350);
  static const accent = Color(0xFFFF8F00);
  static const background = Color(0xFFF5F5F5);
  static const cardBackground = Colors.white;
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFF9800);
  static const danger = Color(0xFFE53935);
  static const info = Color(0xFF2196F3);

  static Color statusColor(String estado) {
    switch (estado) {
      case 'desembolsado':
      case 'aprobado':
      case 'activo':
      case 'exitoso':
        return success;
      case 'rechazado':
      case 'moroso':
      case 'fallido':
      case 'castigado':
        return danger;
      case 'condicionado':
      case 'pendiente':
      case 'en_evaluacion':
      case 'recibido_comite':
      case 'enviado':
      case 'prospecto':
        return warning;
      default:
        return info;
    }
  }

  static String estadoLabel(String estado) {
    switch (estado) {
      case 'desembolsado': return 'Desembolsado';
      case 'aprobado': return 'Aprobado';
      case 'condicionado': return 'Condicionado';
      case 'rechazado': return 'Rechazado';
      case 'en_evaluacion': return 'En Evaluación';
      case 'recibido_comite': return 'Recibido Comité';
      case 'enviado': return 'Enviado';
      case 'borrador': return 'Borrador';
      case 'pendiente_envio': return 'Pendiente Envío';
      case 'activo': return 'Activo';
      case 'moroso': return 'Moroso';
      case 'castigado': return 'Castigado';
      case 'retirado': return 'Retirado';
      case 'prospecto': return 'Prospecto';
      default: return estado;
    }
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryRed,
        primary: AppColors.primaryRed,
        secondary: AppColors.accent,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      dividerTheme: const DividerThemeData(space: 1, thickness: 1),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(AppColors.primaryRed.withAlpha(20)),
        dataRowColor: WidgetStateProperty.all(Colors.white),
      ),
    );
  }
}
