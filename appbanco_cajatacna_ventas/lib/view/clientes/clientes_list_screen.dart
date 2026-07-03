import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/cliente_viewmodel.dart';
import '../../ui/components/ct_widgets.dart';
import '../../ui/theme/app_theme.dart';
import 'cliente_detalle_screen.dart';

class ClientesListScreen extends StatefulWidget {
  const ClientesListScreen({super.key});

  @override
  State<ClientesListScreen> createState() => _ClientesListScreenState();
}

class _ClientesListScreenState extends State<ClientesListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClienteViewModel>().loadClientes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClienteViewModel>();

    if (vm.isLoading && vm.clientes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => vm.loadClientes(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: vm.clientes.length,
        itemBuilder: (context, index) {
          final c = vm.clientes[index];
          final nombre = c.nombreCompleto ?? '${c.nombres ?? ""} ${c.apellidos ?? ""}'.trim();
          return CtCard(
            onTap: () {
              if (c.userId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClienteDetalleScreen(clienteId: c.userId!),
                  ),
                );
              }
            },
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryRed,
                child: Text(
                  (nombre.isNotEmpty ? nombre[0] : '?').toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(nombre.isNotEmpty ? nombre : 'Sin nombre'),
              subtitle: Text(
                '${c.tipoNegocio ?? "N/A"} · ${c.zonaNegocio ?? "N/A"}\n'
                '${c.estadoCliente ?? "prospecto"}',
              ),
              trailing: c.dni != null
                  ? Text(c.dni!, style: const TextStyle(color: AppColors.textLight, fontSize: 12))
                  : null,
            ),
          );
        },
      ),
    );
  }
}
