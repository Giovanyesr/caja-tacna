import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/ficha_viewmodel.dart';
import '../../model/ficha_campo.dart';
import 'ficha_form_screen.dart';
import 'ficha_detalle_screen.dart';
import '../m5/solicitud_list_screen.dart';

class FichasListScreen extends StatefulWidget {
  const FichasListScreen({super.key});

  @override
  State<FichasListScreen> createState() => _FichasListScreenState();
}

class _FichasListScreenState extends State<FichasListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FichaViewModel>().loadFichas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FichaViewModel>();

    return Scaffold(
      body: _buildBody(vm),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'solicitudes',
            child: const Icon(Icons.assignment),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SolicitudListScreen()),
            ),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'ficha',
            child: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FichaFormScreen()),
            ).then((_) => vm.loadFichas()),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(FichaViewModel vm) {
    if (vm.isLoading && vm.fichas.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.fichas.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay fichas registradas'),
            SizedBox(height: 8),
            Text('Presiona + para crear una nueva', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => vm.loadFichas(),
      child: ListView.builder(
        itemCount: vm.fichas.length,
        itemBuilder: (context, index) {
          final ficha = vm.fichas[index];
          return _FichaTile(ficha: ficha, onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FichaDetalleScreen(fichaId: ficha.id),
              ),
            );
          });
        },
      ),
    );
  }
}

class _FichaTile extends StatelessWidget {
  final FichaCampo ficha;
  final VoidCallback onTap;

  const _FichaTile({required this.ficha, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isComplete = ficha.estadoFicha == 'completada';
    final isBorrador = ficha.estadoFicha == 'borrador';
    final isOffline = ficha.creadaOffline;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: isComplete ? Colors.green : (isBorrador ? Colors.orange : Colors.blue),
          child: Icon(
            isComplete ? Icons.check : (isBorrador ? Icons.edit : Icons.sync),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(ficha.nombreCliente, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${ficha.tipoVisitaLabel} · ${ficha.negocioNombre ?? "Sin negocio"}'
          '${ficha.scoreObtenido > 0 ? " · Score: ${ficha.scoreObtenido.toStringAsFixed(0)}" : ""}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOffline)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(Icons.cloud_off, size: 14, color: Colors.grey),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isComplete ? Colors.green.withAlpha(30) : Colors.orange.withAlpha(30),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                ficha.estadoLabel,
                style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.bold,
                  color: isComplete ? Colors.green : Colors.orange,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
