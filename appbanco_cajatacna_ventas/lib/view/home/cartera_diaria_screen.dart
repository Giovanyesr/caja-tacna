import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/cartera_viewmodel.dart';
import '../../viewmodel/auth_oficial_viewmodel.dart';
import '../../viewmodel/estado_viewmodel.dart';
import '../m5/solicitud_detalle_screen.dart';

class CarteraDiariaScreen extends StatefulWidget {
  const CarteraDiariaScreen({super.key});

  @override
  State<CarteraDiariaScreen> createState() => _CarteraDiariaScreenState();
}

class _CarteraDiariaScreenState extends State<CarteraDiariaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarteraViewModel>().loadCartera();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthOficialViewModel>();
    final carteraViewModel = context.watch<CarteraViewModel>();

    return _buildBody(carteraViewModel, authViewModel);
  }

  Widget _buildBody(CarteraViewModel vm, AuthOficialViewModel auth) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(vm.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => vm.loadCartera(),
              child: const Text("Reintentar"),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => vm.loadCartera(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).colorScheme.primaryContainer.withAlpha(50),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn("Total Visitas", vm.totalVisitas.toString()),
                _buildStatColumn("Realizadas", vm.visitasRealizadas.toString()),
                _buildStatColumn("Pendientes", vm.pendientes.toString()),
              ],
            ),
          ),
          Expanded(
            child: vm.clientes.isEmpty
                ? const Center(child: Text("No hay visitas planificadas para hoy"))
                : ListView.separated(
                    itemCount: vm.clientes.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final cliente = vm.clientes[index];
                      final isVisitado = cliente.estado == "Visitado";
                       return ListTile(
                        onTap: () async {
                          final sid = cliente.solicitudId ?? cliente.id;
                          if (cliente.tipoGestion.toLowerCase() == 'nueva_solicitud' && sid != null) {
                            final evm = context.read<EstadoViewModel>();
                            final nav = Navigator.of(context);
                            await evm.loadSolicitudes();
                            final matching = evm.solicitudes.where((s) => s.id == sid).toList();
                            if (matching.isNotEmpty && mounted) {
                              nav.push(
                                MaterialPageRoute(builder: (_) => SolicitudDetalleScreen(solicitud: matching.first)),
                              ).then((_) => vm.loadCartera());
                            }
                          }
                        },
                        leading: CircleAvatar(
                          backgroundColor: isVisitado ? Colors.green : Colors.orange,
                          child: Icon(
                            isVisitado ? Icons.check : Icons.schedule,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(cliente.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          "${cliente.tipoGestion == 'nueva_solicitud' ? 'NUEVA_SOLICITUD' : cliente.tipoGestion}${cliente.montoEstimado != null ? ' · S/ ${cliente.montoEstimado!.toStringAsFixed(0)}' : ''}"
                          "${cliente.horaSugerida != null ? ' · ${cliente.horaSugerida}' : ''}",
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isVisitado ? Colors.green : Colors.orange).withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            cliente.estado.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isVisitado ? Colors.green : Colors.orange,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
