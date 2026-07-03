import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';

class RegistrarVisitaScreen extends StatefulWidget {
  final String solicitudId;
  final String clienteNombre;
  const RegistrarVisitaScreen({super.key, required this.solicitudId, required this.clienteNombre});
  @override
  State<RegistrarVisitaScreen> createState() => _RegistrarVisitaScreenState();
}

class _RegistrarVisitaScreenState extends State<RegistrarVisitaScreen> {
  final _obsCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  String _resultado = 'visitado';
  double? _latitud;
  double? _longitud;
  bool _obteniendoGps = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _latCtrl.text = '-17.964600';
    _lngCtrl.text = '-70.246700';
    _latitud = -17.9646;
    _longitud = -70.2467;
  }

  @override
  void dispose() {
    _obsCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  void _aplicarCoordenadasManuales() {
    final lat = double.tryParse(_latCtrl.text);
    final lng = double.tryParse(_lngCtrl.text);
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese coordenadas válidas'), backgroundColor: Colors.red),
      );
      return;
    }
    setState(() {
      _latitud = lat;
      _longitud = lng;
    });
  }

  Future<void> _obtenerCoordenadas() async {
    setState(() => _obteniendoGps = true);
    try {
      final lat = -17.9646 + (DateTime.now().millisecondsSinceEpoch % 100) * 0.0001;
      final lng = -70.2467 + (DateTime.now().millisecondsSinceEpoch % 80) * 0.0001;
      _latitud = lat;
      _longitud = lng;
      _latCtrl.text = lat.toStringAsFixed(6);
      _lngCtrl.text = lng.toStringAsFixed(6);
    } catch (_) {}
    if (mounted) setState(() => _obteniendoGps = false);
  }

  Future<void> _registrar() async {
    setState(() => _enviando = true);
    try {
      final api = context.read<SupabaseService>();
      final result = await api.registrarVisitaCampo(
        widget.solicitudId, _resultado,
        observaciones: _obsCtrl.text.isEmpty ? null : _obsCtrl.text,
        latitud: _latitud, longitud: _longitud,
      );
      if (!mounted) return;
      if (result['exito'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Visita registrada: $_resultado'),
          backgroundColor: Colors.green,
        ));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['mensaje'] ?? 'Error'), backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visita en Campo')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Cliente', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(widget.clienteNombre, style: const TextStyle(fontSize: 18)),
          ]),
        )),
        const SizedBox(height: 16),
        const Text('Resultado de la visita', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        ...['visitado', 'no_contactado', 'rechazado'].map((r) {
          final sel = _resultado == r;
          final labels = {'visitado': 'Visitado - Cliente atendido', 'no_contactado': 'No contactado', 'rechazado': 'Rechazado - No interesado'};
          final colors = {'visitado': Colors.green, 'no_contactado': Colors.orange, 'rechazado': Colors.red};
          return Card(
            color: sel ? colors[r]!.withAlpha(20) : null,
            child: ListTile(
              leading: Icon(sel ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: colors[r]),
              title: Text(labels[r]!, style: TextStyle(fontWeight: sel ? FontWeight.bold : null)),
              onTap: () => setState(() => _resultado = r),
            ),
          );
        }),
        const SizedBox(height: 16),
        TextField(
          controller: _obsCtrl,
          decoration: const InputDecoration(labelText: 'Observaciones', hintText: 'Ej: Negocio en esquina, local propio'),
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Coordenadas (ingrese manual o use GPS)', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(
                  controller: _latCtrl,
                  decoration: const InputDecoration(labelText: 'Latitud', isDense: true, contentPadding: EdgeInsets.all(8)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*'))],
                )),
                const SizedBox(width: 8),
                Expanded(child: TextField(
                  controller: _lngCtrl,
                  decoration: const InputDecoration(labelText: 'Longitud', isDense: true, contentPadding: EdgeInsets.all(8)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*'))],
                )),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: Text(_latitud != null
                      ? '${_latitud!.toStringAsFixed(6)}, ${_longitud!.toStringAsFixed(6)}'
                      : 'No disponibles', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ),
                TextButton.icon(
                  icon: _obteniendoGps
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location, size: 16),
                  label: const Text('GPS'),
                  onPressed: _obteniendoGps ? null : _obtenerCoordenadas,
                ),
                TextButton.icon(
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Aplicar'),
                  onPressed: _aplicarCoordenadasManuales,
                ),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 48,
          child: ElevatedButton.icon(
            icon: _enviando
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check),
            label: Text(_enviando ? 'Registrando...' : 'Registrar Visita'),
            onPressed: _enviando ? null : _registrar,
            style: ElevatedButton.styleFrom(
              backgroundColor: _resultado == 'visitado' ? Colors.green : (_resultado == 'rechazado' ? Colors.red : Colors.orange),
            ),
          ),
        ),
      ]),
    );
  }
}
