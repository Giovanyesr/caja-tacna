import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../viewmodel/ruta_viewmodel.dart';
import '../../model/cliente_visita.dart';

class MapaRutaScreen extends StatefulWidget {
  const MapaRutaScreen({super.key});

  @override
  State<MapaRutaScreen> createState() => _MapaRutaScreenState();
}

class _MapaRutaScreenState extends State<MapaRutaScreen> {
  final MapController _mapController = MapController();
  ClienteVisita? _clienteSeleccionado;
  bool _mostrarLista = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RutaViewModel>().loadCartera();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RutaViewModel>();
    final clientes = vm.rutaOptimizada;

    return Scaffold(
      body: Stack(
        children: [
          _buildMapa(vm, clientes),
          _buildHeader(vm),
          if (_clienteSeleccionado != null) _buildFichaRapida(vm),
          _buildBotonesAccion(vm),
          if (_mostrarLista) _buildListaClientes(vm, clientes),
        ],
      ),
    );
  }

  Widget _buildMapa(RutaViewModel vm, List<ClienteVisita> clientes) {
    final markers = <Marker>[];
    for (int i = 0; i < clientes.length; i++) {
      final c = clientes[i];
      if (c.latitud == null || c.longitud == null) continue;
      markers.add(Marker(
        point: LatLng(c.latitud!, c.longitud!),
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => setState(() => _clienteSeleccionado = c),
          child: Icon(
            Icons.location_on,
            size: 36,
            color: _colorPrioridad(c),
          ),
        ),
      ));
    }
    if (vm.posicionActual != null) {
      markers.add(Marker(
        point: LatLng(vm.posicionActual!.latitude, vm.posicionActual!.longitude),
        width: 40,
        height: 40,
        child: const Icon(Icons.my_location, size: 36, color: Colors.blue),
      ));
    }

    final polylines = <Polyline>[];
    if (vm.rutaOptimizada.length > 1) {
      final puntos = <LatLng>[];
      if (vm.posicionActual != null) {
        puntos.add(LatLng(vm.posicionActual!.latitude, vm.posicionActual!.longitude));
      }
      for (final c in vm.rutaOptimizada) {
        if (c.latitud != null && c.longitud != null) {
          puntos.add(LatLng(c.latitud!, c.longitud!));
        }
      }
      if (puntos.length > 1) {
        polylines.add(Polyline(
          points: puntos,
          color: Colors.orange.withAlpha(180),
          strokeWidth: 3,
        ));
      }
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _centroInicial(clientes, vm),
        initialZoom: 13,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.cajatacna.appbanco_cajatacna_ventas',
        ),
        PolylineLayer(polylines: polylines),
        MarkerLayer(markers: markers),
      ],
    );
  }

  LatLng _centroInicial(List<ClienteVisita> clientes, RutaViewModel vm) {
    if (vm.posicionActual != null) {
      return LatLng(vm.posicionActual!.latitude, vm.posicionActual!.longitude);
    }
    for (final c in clientes) {
      if (c.latitud != null && c.longitud != null) {
        return LatLng(c.latitud!, c.longitud!);
      }
    }
    return const LatLng(-12.0653, -75.2049);
  }

  Color _colorPrioridad(ClienteVisita c) {
    if (c.estado == 'Visitado') return Colors.grey;
    if (c.scoreObtenido != null && c.scoreObtenido! < 30) return Colors.red;
    if (c.scoreObtenido != null && c.scoreObtenido! < 60) return Colors.orange;
    return Colors.green;
  }

  Widget _buildHeader(RutaViewModel vm) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, left: 16, right: 16, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(180),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: Row(
          children: [
            const Icon(Icons.route, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${vm.visitasRealizadas}/${vm.totalVisitas} visitas',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              vm.tieneGps ? 'GPS OK' : 'GPS off',
              style: TextStyle(
                color: vm.tieneGps ? Colors.greenAccent : Colors.redAccent,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFichaRapida(RutaViewModel vm) {
    final c = _clienteSeleccionado!;
    return Positioned(
      bottom: 160,
      left: 16,
      right: 16,
      child: Card(
        color: Colors.grey[900],
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.person, color: _colorPrioridad(c)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => setState(() => _clienteSeleccionado = null),
                  ),
                ],
              ),
              Text('${c.tipoGestion} · ${c.estado}', style: const TextStyle(color: Colors.white70)),
              if (c.montoEstimado != null)
                Text('S/ ${c.montoEstimado!.toStringAsFixed(0)}', style: const TextStyle(color: Colors.amber)),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Navegar'),
                    onPressed: () => _navegar(vm, c),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBotonesAccion(RutaViewModel vm) {
    return Positioned(
      right: 16,
      bottom: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'gps',
            backgroundColor: vm.tieneGps ? Colors.green : Colors.red,
            onPressed: () => vm.ubicacionActual(),
            child: const Icon(Icons.gps_fixed),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'optimizar',
            backgroundColor: Colors.orange,
            onPressed: vm.tieneGps ? () => vm.optimizarRuta() : null,
            child: const Icon(Icons.route),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'lista',
            backgroundColor: Colors.blueGrey,
            onPressed: () => setState(() => _mostrarLista = !_mostrarLista),
            child: Icon(_mostrarLista ? Icons.map : Icons.list),
          ),
        ],
      ),
    );
  }

  Widget _buildListaClientes(RutaViewModel vm, List<ClienteVisita> clientes) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: MediaQuery.of(context).size.height * 0.35,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Ruta optimizada', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  const Spacer(),
                  Text('${clientes.length} visitas', style: const TextStyle(color: Colors.white54)),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: clientes.length,
                itemBuilder: (_, i) {
                  final c = clientes[i];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: _colorPrioridad(c),
                      child: Text('${i + 1}', style: const TextStyle(fontSize: 11, color: Colors.white)),
                    ),
                    title: Text(c.nombre, style: const TextStyle(color: Colors.white, fontSize: 14)),
                    subtitle: Text('${c.tipoGestion} · ${c.estado}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                    onTap: () {
                      if (c.latitud != null && c.longitud != null) {
                        _mapController.move(LatLng(c.latitud!, c.longitud!), 16);
                        setState(() {
                          _clienteSeleccionado = c;
                          _mostrarLista = false;
                        });
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navegar(RutaViewModel vm, ClienteVisita cliente) async {
    final url = vm.urlNavegacion(cliente);
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
