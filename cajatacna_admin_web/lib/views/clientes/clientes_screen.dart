import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import 'cliente_detalle_screen.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientesViewModel>().loadClientes();
    });
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<ClientesViewModel>().nextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClientesViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por DNI, nombres o apellidos...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); vm.setBusqueda(''); })
                    : null,
              ),
              onSubmitted: (v) => vm.setBusqueda(v),
            ),
          ),
          Expanded(
            child: vm.loading && vm.items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : vm.items.isEmpty
                    ? const Center(child: Text('Sin resultados', style: TextStyle(color: Colors.grey)))
                    : Scrollbar(
                        controller: _scrollCtrl,
                        child: ListView.builder(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.all(16),
                          itemCount: vm.items.length + (vm.loading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= vm.items.length) {
                              return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                            }
                            final item = vm.items[index] as Map<String, dynamic>;
                            final nombre = '${item['nombres'] ?? ''} ${item['apellidos'] ?? ''}'.trim();
                            return Card(
                              child: ListTile(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClienteDetalleScreen(dni: item['dni'] as String))),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.red,
                                  child: Text(
                                    (nombre.isNotEmpty ? nombre[0] : '?').toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                title: Text(nombre.isNotEmpty ? nombre : 'Sin nombre'),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${item['tipo_negocio'] ?? 'N/A'} · ${item['zona_negocio'] ?? 'N/A'}'),
                                    Text(item['estado_cliente']?.toString() ?? 'prospecto', style: const TextStyle(color: Colors.grey)),
                                  ],
                                ),
                                trailing: item['dni'] != null
                                    ? Text(item['dni']!.toString(), style: const TextStyle(color: Colors.grey, fontSize: 12))
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
