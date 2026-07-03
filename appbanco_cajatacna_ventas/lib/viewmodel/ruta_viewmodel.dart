import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../model/cliente_visita.dart';
import '../services/supabase_service.dart';

const double _radioTierraKm = 6371.0;

class RutaViewModel extends ChangeNotifier {
  final SupabaseService _api;

  RutaViewModel(this._api);

  List<ClienteVisita> _clientes = [];
  List<ClienteVisita> get clientes => _clientes;

  List<ClienteVisita> _rutaOptimizada = [];
  List<ClienteVisita> get rutaOptimizada => _rutaOptimizada;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _tieneGps = false;
  bool get tieneGps => _tieneGps;

  Position? _posicionActual;
  Position? get posicionActual => _posicionActual;

  String? _direccionActual;
  String? get direccionActual => _direccionActual;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int totalVisitas = 0;
  int visitasRealizadas = 0;
  int pendientes = 0;

  Future<void> loadCartera() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getCartera();
      _clientes = data.map((j) => ClienteVisita.fromJson(j)).toList();
      _rutaOptimizada = List.from(_clientes);
      _actualizarStats();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar cartera: $e';
      notifyListeners();
    }
  }

  Future<void> ubicacionActual() async {
    bool servicio = await Geolocator.isLocationServiceEnabled();
    if (!servicio) {
      _errorMessage = 'GPS desactivado. Actívalo en ajustes.';
      notifyListeners();
      return;
    }
    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.deniedForever) {
      _errorMessage = 'Permiso de ubicación denegado permanentemente.';
      notifyListeners();
      return;
    }
    try {
      _posicionActual = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _tieneGps = true;
      _direccionActual = '${_posicionActual!.latitude}, ${_posicionActual!.longitude}';
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error obteniendo GPS: $e';
      notifyListeners();
    }
  }

  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final places = await placemarkFromCoordinates(lat, lng);
      if (places.isNotEmpty) {
        final p = places.first;
        return '${p.street ?? ""}, ${p.locality ?? ""}, ${p.administrativeArea ?? ""}';
      }
    } catch (_) {}
    return '$lat, $lng';
  }

  void optimizarRuta() {
    if (_clientes.isEmpty) return;
    final sinVisitar = _clientes.where((c) => c.estado != 'Visitado').toList();
    if (sinVisitar.isEmpty) {
      _rutaOptimizada = List.from(_clientes);
      notifyListeners();
      return;
    }

    double latActual;
    double lngActual;
    if (_posicionActual != null) {
      latActual = _posicionActual!.latitude;
      lngActual = _posicionActual!.longitude;
    } else if (_clientes.any((c) => c.latitud != null && c.longitud != null)) {
      final primero = _clientes.firstWhere((c) => c.latitud != null && c.longitud != null);
      latActual = primero.latitud!;
      lngActual = primero.longitud!;
    } else {
      _rutaOptimizada = List.from(_clientes);
      notifyListeners();
      return;
    }

    final ordenados = <ClienteVisita>[];
    final restantes = List<ClienteVisita>.from(sinVisitar);

    while (restantes.isNotEmpty) {
      int masCercano = -1;
      double minDist = double.infinity;
      for (int i = 0; i < restantes.length; i++) {
        final c = restantes[i];
        if (c.latitud == null || c.longitud == null) continue;
        final d = _distanciaHaversine(latActual, lngActual, c.latitud!, c.longitud!);
        if (d < minDist) {
          minDist = d;
          masCercano = i;
        }
      }
      if (masCercano == -1) {
        _errorMessage = 'Sin coordenadas: ${restantes.length} clientes no se pueden ruteaar.';
        ordenados.addAll(restantes);
        restantes.clear();
        break;
      }
      final elegido = restantes.removeAt(masCercano);
      ordenados.add(elegido);
      if (elegido.latitud != null && elegido.longitud != null) {
        latActual = elegido.latitud!;
        lngActual = elegido.longitud!;
      }
    }
    final visitados = _clientes.where((c) => c.estado == 'Visitado').toList();
    _rutaOptimizada = [...visitados, ...ordenados];
    notifyListeners();
  }

  double _distanciaHaversine(double lat1, double lng1, double lat2, double lng2) {
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return _radioTierraKm * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180.0;

  String urlNavegacion(ClienteVisita cliente) {
    if (cliente.latitud == null || cliente.longitud == null) return '';
    final lat = cliente.latitud!;
    final lng = cliente.longitud!;
    return 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving';
  }

  bool puntoDentroPoligono(double lat, double lng, List<List<double>> poligono) {
    int n = poligono.length;
    bool dentro = false;
    for (int i = 0, j = n - 1; i < n; j = i++) {
      if (((poligono[i][1] > lng) != (poligono[j][1] > lng)) &&
          (lat < (poligono[j][0] - poligono[i][0]) * (lng - poligono[i][1]) / (poligono[j][1] - poligono[i][1]) + poligono[i][0])) {
        dentro = !dentro;
      }
    }
    return dentro;
  }

  void _actualizarStats() {
    totalVisitas = _clientes.length;
    visitasRealizadas = _clientes.where((c) => c.estado == 'Visitado').length;
    pendientes = totalVisitas - visitasRealizadas;
  }
}
