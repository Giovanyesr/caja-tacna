import 'package:flutter_test/flutter_test.dart';
import 'package:appbanco_cajatacna_ventas/ui/theme/app_theme.dart';

void main() {
  test('Tema tiene colores definidos', () {
    expect(AppColors.primaryRed, isNotNull);
    expect(AppTheme.lightTheme, isNotNull);
  });
}
