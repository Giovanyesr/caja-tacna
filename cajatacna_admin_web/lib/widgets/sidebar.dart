import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final VoidCallback onLogout;
  final String userName;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onLogout,
    this.userName = 'Administrador',
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Dashboard', Icons.dashboard, 0),
      ('Solicitudes', Icons.assignment, 1),
      ('Clientes', Icons.people, 2),
      ('Asesores', Icons.badge, 3),
      ('Cartera', Icons.account_balance, 4),
      ('Reportes', Icons.bar_chart, 5),
      ('Configuración', Icons.settings, 6),
    ];

    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.primaryDark,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(2, 0))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Row(
              children: [
                Image.asset('img/logo_cajatacna.png', height: 32, fit: BoxFit.contain),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Caja Tacna', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = selectedIndex == item.$3;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white.withAlpha(25) : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: Icon(item.$2, color: isSelected ? Colors.white : Colors.white70, size: 22),
                    title: Text(item.$1, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 14)),
                    dense: true,
                    onTap: () => onItemSelected(item.$3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                );
              },
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userName, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout, color: Colors.white70, size: 18),
                  label: const Text('Cerrar sesión', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
