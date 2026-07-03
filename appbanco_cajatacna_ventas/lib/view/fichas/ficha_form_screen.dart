import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/ficha_viewmodel.dart';

class FichaFormScreen extends StatefulWidget {
  final String? fichaId;
  final String? rutaClienteUserId;
  final String? rutaNombre;
  final String? rutaTipoVisita;
  final double? rutaLatitud;
  final double? rutaLongitud;

  const FichaFormScreen({
    super.key, this.fichaId,
    this.rutaClienteUserId, this.rutaNombre, this.rutaTipoVisita,
    this.rutaLatitud, this.rutaLongitud,
  });

  @override
  State<FichaFormScreen> createState() => _FichaFormScreenState();
}

class _FichaFormScreenState extends State<FichaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _dniCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _referenciaCtrl = TextEditingController();
  final _negocioCtrl = TextEditingController();
  final _ingresoCtrl = TextEditingController();
  final _gastoCtrl = TextEditingController();
  final _patrimonioCtrl = TextEditingController();
  final _activosCtrl = TextEditingController();
  final _pasivosCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  String _tipoVisita = 'prospeccion';
  String _rubroNegocio = 'comercio';
  String? _tipoCliente;
  bool _isOffline = false;
  bool _saving = false;
  Position? _posicion;
  bool _gpsCargando = false;

  @override
  void initState() {
    super.initState();
    if (widget.rutaNombre != null) _nombreCtrl.text = widget.rutaNombre!;
    if (widget.rutaTipoVisita != null) _tipoVisita = widget.rutaTipoVisita!;
    if (widget.rutaLatitud != null || widget.rutaLongitud != null) {
      _posicion = Position(
        latitude: widget.rutaLatitud ?? 0,
        longitude: widget.rutaLongitud ?? 0,
        timestamp: DateTime.now(),
        accuracy: 0, altitude: 0, heading: 0, speed: 0,
        speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0,
      );
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _dniCtrl.dispose();
    _telefonoCtrl.dispose();
    _direccionCtrl.dispose();
    _referenciaCtrl.dispose();
    _negocioCtrl.dispose();
    _ingresoCtrl.dispose();
    _gastoCtrl.dispose();
    _patrimonioCtrl.dispose();
    _activosCtrl.dispose();
    _pasivosCtrl.dispose();
    _montoCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _capturarGps() async {
    setState(() => _gpsCargando = true);
    try {
      bool servicio = await Geolocator.isLocationServiceEnabled();
      if (!servicio) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activa el GPS en ajustes')),
          );
        }
        return;
      }
      LocationPermission permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.deniedForever) return;
      _posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error GPS: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _gpsCargando = false);
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = {
      'tipo_visita': _tipoVisita,
      'prospecto_nombre': _nombreCtrl.text,
      if (_dniCtrl.text.isNotEmpty) 'prospecto_dni': _dniCtrl.text,
      if (_telefonoCtrl.text.isNotEmpty) 'prospecto_telefono': _telefonoCtrl.text,
      if (_direccionCtrl.text.isNotEmpty) 'direccion': _direccionCtrl.text,
      if (_referenciaCtrl.text.isNotEmpty) 'referencia': _referenciaCtrl.text,
      if (_tipoCliente != null) 'tipo_cliente': _tipoCliente,
      'negocio_nombre': _negocioCtrl.text,
      'negocio_rubro': _rubroNegocio,
      'ingreso_declarado': double.tryParse(_ingresoCtrl.text) ?? 0,
      'gasto_declarado': double.tryParse(_gastoCtrl.text) ?? 0,
      'patrimonio': double.tryParse(_patrimonioCtrl.text) ?? 0,
      'activos': double.tryParse(_activosCtrl.text) ?? 0,
      'pasivos': double.tryParse(_pasivosCtrl.text) ?? 0,
      'monto_solicitado': double.tryParse(_montoCtrl.text) ?? 0,
      'observaciones': _obsCtrl.text,
      'latitud': _posicion?.latitude,
      'longitud': _posicion?.longitude,
      'creada_offline': _isOffline,
      if (widget.rutaClienteUserId != null) 'cliente_user_id': widget.rutaClienteUserId,
    };

    final vm = context.read<FichaViewModel>();
    final ok = widget.fichaId != null
        ? await vm.actualizarFicha(widget.fichaId!, data)
        : await vm.crearFicha(data);

    if (mounted) {
      setState(() => _saving = false);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ficha guardada')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(vm.errorMessage ?? 'Error al guardar')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fichaId != null ? 'Editar Ficha' : 'Nueva Ficha'),
        actions: [
          if (_posicion != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(Icons.gps_fixed, size: 18, color: Colors.greenAccent),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader('Ubicación'),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: _gpsCargando
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.gps_fixed),
                    label: Text(_posicion != null
                        ? '${_posicion!.latitude.toStringAsFixed(4)}, ${_posicion!.longitude.toStringAsFixed(4)}'
                        : 'Capturar GPS'),
                    onPressed: _gpsCargando ? null : _capturarGps,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _sectionHeader('Datos de la Visita'),
            DropdownButtonFormField<String>(
              initialValue: _tipoVisita,
              decoration: const InputDecoration(labelText: 'Tipo de visita'),
              items: const [
                DropdownMenuItem(value: 'prospeccion', child: Text('Prospección')),
                DropdownMenuItem(value: 'renovacion', child: Text('Renovación')),
                DropdownMenuItem(value: 'seguimiento', child: Text('Seguimiento')),
                DropdownMenuItem(value: 'cobranza', child: Text('Cobranza')),
              ],
              onChanged: (v) => setState(() => _tipoVisita = v!),
            ),
            const SizedBox(height: 16),

            _sectionHeader('Datos del Cliente'),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
              validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dniCtrl,
                    decoration: const InputDecoration(labelText: 'DNI'),
                    maxLength: 8,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _telefonoCtrl,
                    decoration: const InputDecoration(labelText: 'Teléfono'),
                    keyboardType: TextInputType.phone,
                    maxLength: 9,
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: _direccionCtrl,
              decoration: const InputDecoration(labelText: 'Dirección'),
            ),
            TextFormField(
              controller: _referenciaCtrl,
              decoration: const InputDecoration(labelText: 'Referencia'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _tipoCliente,
              decoration: const InputDecoration(labelText: 'Tipo de cliente'),
              items: const [
                DropdownMenuItem(value: 'nuevo', child: Text('Nuevo')),
                DropdownMenuItem(value: 'regular', child: Text('Regular')),
                DropdownMenuItem(value: 'premium', child: Text('Premium')),
                DropdownMenuItem(value: 'vip', child: Text('VIP')),
              ],
              onChanged: (v) => setState(() => _tipoCliente = v),
            ),
            const SizedBox(height: 16),

            _sectionHeader('Datos del Negocio'),
            TextFormField(
              controller: _negocioCtrl,
              decoration: const InputDecoration(labelText: 'Nombre del negocio'),
              validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _rubroNegocio,
              decoration: const InputDecoration(labelText: 'Rubro'),
              items: 'bodega,ferreteria,restaurante,transporte,agro,confecciones,comercio,taller,otro'
                  .split(',')
                  .map((r) => DropdownMenuItem(value: r, child: Text(r[0].toUpperCase() + r.substring(1))))
                  .toList(),
              onChanged: (v) => setState(() => _rubroNegocio = v!),
            ),
            const SizedBox(height: 16),

            _sectionHeader('Información Financiera'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ingresoCtrl,
                    decoration: const InputDecoration(labelText: 'Ingreso mensual', prefixText: 'S/ '),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _gastoCtrl,
                    decoration: const InputDecoration(labelText: 'Gasto mensual', prefixText: 'S/ '),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _patrimonioCtrl,
                    decoration: const InputDecoration(labelText: 'Patrimonio', prefixText: 'S/ '),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _activosCtrl,
                    decoration: const InputDecoration(labelText: 'Activos', prefixText: 'S/ '),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _pasivosCtrl,
              decoration: const InputDecoration(labelText: 'Pasivos', prefixText: 'S/ '),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _montoCtrl,
              decoration: const InputDecoration(labelText: 'Monto solicitado', prefixText: 'S/ '),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _obsCtrl,
              decoration: const InputDecoration(labelText: 'Observaciones'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text('Guardar sin conexión'),
              subtitle: const Text('Se sincronizará automáticamente'),
              value: _isOffline,
              onChanged: (v) => setState(() => _isOffline = v),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _saving ? null : _guardar,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('GUARDAR FICHA'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}
