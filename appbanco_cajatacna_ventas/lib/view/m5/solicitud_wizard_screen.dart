import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/solicitud_viewmodel.dart';
import '../../viewmodel/documento_viewmodel.dart';
import '../../ui/components/firma_pad_dialog.dart';
import '../m8/transmision_screen.dart';

class SolicitudWizardScreen extends StatefulWidget {
  const SolicitudWizardScreen({super.key});

  @override
  State<SolicitudWizardScreen> createState() => _SolicitudWizardScreenState();
}

class _SolicitudWizardScreenState extends State<SolicitudWizardScreen> {
  int _paso = 1;
  String? _solicitudId;

  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _docCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _correoCtr = TextEditingController();

  String _estadoCivil = 'soltero';
  String _gradoInstruccion = 'secundaria';
  String _fechaNacimiento = '';

  // Paso 2
  String _tipoNegocio = 'comercio';
  final _negocioCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  int _antiguedadAnos = 2;
  int _antiguedadMeses = 0;
  final _ingresosCtrl = TextEditingController();
  final _gastosCtrl = TextEditingController();
  final _patrimonioCtrl = TextEditingController();
  final _destinoCtrl = TextEditingController();
  String _actividadEconomica = 'comercio';

  // Paso 3
  double _monto = 5000;
  int _plazo = 12;
  String _moneda = 'PEN';
  String _tipoCuota = 'mensual';
  String _garantia = 'sin_garantia';

  // Paso 4
  bool _datosVeraces = false;
  bool _enviando = false;
  String? _firmaFilePath;

  Future<void> _abrirFirma() async {
    final file = await showDialog<File>(
      context: context,
      builder: (_) => const FirmaPadDialog(),
    );
    if (file != null) {
      setState(() => _firmaFilePath = file.path);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      if (args != null) {
        if (args['monto'] != null) _monto = (args['monto'] as num).toDouble();
        if (args['plazo'] != null) _plazo = args['plazo'] as int;
        setState(() {});
      }
      context.read<SolicitudViewModel>().simularCredito(_monto, _plazo);
    });
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _docCtrl.dispose();
    _telefonoCtrl.dispose();
    _correoCtr.dispose();
    _negocioCtrl.dispose();
    _direccionCtrl.dispose();
    _ingresosCtrl.dispose();
    _gastosCtrl.dispose();
    _patrimonioCtrl.dispose();
    _destinoCtrl.dispose();
    super.dispose();
  }

  bool _validarPaso() {
    if (_paso == 1) {
      if (_nombreCtrl.text.isEmpty || _apellidoCtrl.text.isEmpty) return false;
      if (_docCtrl.text.length != 8) return false;
      return true;
    }
    if (_paso == 2) {
      if (_negocioCtrl.text.isEmpty || _direccionCtrl.text.isEmpty) return false;
      if ((_antiguedadAnos * 12 + _antiguedadMeses) < 6) return false;
      return true;
    }
    return true;
  }

  Future<void> _guardarBorrador() async {
    final vm = context.read<SolicitudViewModel>();
    final data = _buildData();
    data['estado'] = 'borrador';
    data['paso_alcanzado'] = _paso;
    data['pendiente_sync'] = false;

    if (_solicitudId != null) {
      await vm.actualizarSolicitud(_solicitudId!, data);
    } else {
      final id = await vm.guardarSolicitud(data);
      if (id != null) _solicitudId = id;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Borrador guardado')),
      );
    }
  }

  Map<String, dynamic> _buildData() {
    final sim = context.read<SolicitudViewModel>().simulacion;
    return {
      'nombres': _nombreCtrl.text,
      'apellidos': _apellidoCtrl.text,
      'documento': _docCtrl.text,
      'fecha_nacimiento': _fechaNacimiento,
      'estado_civil': _estadoCivil,
      'grado_instruccion': _gradoInstruccion,
      'telefono': _telefonoCtrl.text,
      'correo': _correoCtr.text,
      'tipo_negocio': _tipoNegocio,
      'nombre_negocio': _negocioCtrl.text,
      'direccion_negocio': _direccionCtrl.text,
      'antiguedad_anos': _antiguedadAnos,
      'antiguedad_meses': _antiguedadMeses,
      'ingresos_estimados': double.tryParse(_ingresosCtrl.text) ?? 0,
      'gastos_mensuales': double.tryParse(_gastosCtrl.text) ?? 0,
      'patrimonio_estimado': double.tryParse(_patrimonioCtrl.text) ?? 0,
      'destino_credito': _destinoCtrl.text,
      'actividad_economica': _actividadEconomica,
      'monto_solicitado': _monto,
      'plazo_meses': _plazo,
      'moneda': _moneda,
      'tipo_cuota': _tipoCuota,
      'garantia': _garantia,
      'tasa_mensual': sim['tem'] ?? 1.8,
      'cuota_estimada': sim['cuota'] ?? 0,
      'total_pagar': sim['total_pagar'] ?? 0,
      'costo_financiero': sim['costo_financiero'] ?? 0,
    };
  }

  Future<bool> _onWillPop() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Salir del formulario'),
        content: const Text('¿Qué deseas hacer?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 'cancelar'), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, 'descartar'), child: const Text('Descartar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, 'guardar'), child: const Text('Guardar borrador')),
        ],
      ),
    );
    if (result == 'guardar') {
      await _guardarBorrador();
      return true;
    }
    return result == 'descartar';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Solicitud - Paso $_paso/4')),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildProgressBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildPasoActual(),
                ),
              ),
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.grey[900],
      child: Row(
        children: List.generate(4, (i) {
          final paso = i + 1;
          final isActive = paso == _paso;
          final isCompleted = paso < _paso;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? Colors.green : (isActive ? Colors.orange : Colors.grey[700]),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : Text('$paso', style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontSize: 12)),
                  ),
                ),
                if (i < 3) Expanded(
                  child: Container(
                    height: 2,
                    color: paso <= _paso ? Colors.orange : Colors.grey[700],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPasoActual() {
    switch (_paso) {
      case 1: return _paso1();
      case 2: return _paso2();
      case 3: return _paso3();
      case 4: return _paso4();
      default: return const SizedBox();
    }
  }

  Widget _paso1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Datos del Solicitante', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nombreCtrl,
          decoration: const InputDecoration(labelText: 'Nombres *'),
          validator: (v) => (v == null || v.isEmpty) ? 'Obligatorio' : null,
        ),
        TextFormField(
          controller: _apellidoCtrl,
          decoration: const InputDecoration(labelText: 'Apellidos *'),
          validator: (v) => (v == null || v.isEmpty) ? 'Obligatorio' : null,
        ),
        TextFormField(
          controller: _docCtrl,
          decoration: const InputDecoration(labelText: 'Documento *'),
          maxLength: 8,
          keyboardType: TextInputType.number,
          validator: (v) => (v == null || v.length < 8) ? '8 dígitos' : null,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Fecha de nacimiento'),
          subtitle: Text(_fechaNacimiento.isEmpty ? 'Seleccionar' : _fechaNacimiento),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
              firstDate: DateTime(1950),
              lastDate: DateTime.now(),
            );
            if (date != null) setState(() => _fechaNacimiento = date.toIso8601String().split('T')[0]);
          },
        ),
        DropdownButtonFormField<String>(
          initialValue: _estadoCivil,
          decoration: const InputDecoration(labelText: 'Estado civil'),
          items: 'soltero,casado,conviviente,divorciado,viudo'.split(',').map((e) {
            final label = {'soltero':'Soltero','casado':'Casado','conviviente':'Conviviente','divorciado':'Divorciado','viudo':'Viudo'};
            return DropdownMenuItem(value: e, child: Text(label[e] ?? e));
          }).toList(),
          onChanged: (v) => setState(() => _estadoCivil = v!),
        ),
        DropdownButtonFormField<String>(
          initialValue: _gradoInstruccion,
          decoration: const InputDecoration(labelText: 'Grado de instrucción'),
          items: 'primaria,secundaria,tecnico,universitario'.split(',').map((e) {
            final label = {'primaria':'Primaria','secundaria':'Secundaria','tecnico':'Técnico','universitario':'Universitario'};
            return DropdownMenuItem(value: e, child: Text(label[e] ?? e));
          }).toList(),
          onChanged: (v) => setState(() => _gradoInstruccion = v!),
        ),
        TextFormField(
          controller: _telefonoCtrl,
          decoration: const InputDecoration(labelText: 'Teléfono'),
          maxLength: 9,
          keyboardType: TextInputType.phone,
        ),
        TextFormField(
          controller: _correoCtr,
          decoration: const InputDecoration(labelText: 'Correo electrónico (opcional)'),
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }

  Widget _paso2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Datos del Negocio y Destino', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _tipoNegocio,
          decoration: const InputDecoration(labelText: 'Tipo de negocio *'),
          items: 'comercio,servicios,produccion,agropecuario'.split(',').map((e) {
            final label = {'comercio':'Comercio','servicios':'Servicios','produccion':'Producción','agropecuario':'Agropecuario'};
            return DropdownMenuItem(value: e, child: Text(label[e] ?? e));
          }).toList(),
          onChanged: (v) => setState(() => _tipoNegocio = v!),
        ),
        TextFormField(
          controller: _negocioCtrl,
          decoration: const InputDecoration(labelText: 'Nombre del negocio *'),
          validator: (v) => (v == null || v.isEmpty) ? 'Obligatorio' : null,
        ),
        TextFormField(
          controller: _direccionCtrl,
          decoration: const InputDecoration(labelText: 'Dirección del negocio *'),
          validator: (v) => (v == null || v.isEmpty) ? 'Obligatorio' : null,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(labelText: 'Antigüedad (años)'),
                keyboardType: TextInputType.number,
                initialValue: _antiguedadAnos.toString(),
                onChanged: (v) => _antiguedadAnos = int.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(labelText: 'Meses'),
                keyboardType: TextInputType.number,
                initialValue: _antiguedadMeses.toString(),
                onChanged: (v) => _antiguedadMeses = int.tryParse(v) ?? 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _ingresosCtrl,
          decoration: const InputDecoration(labelText: 'Ingresos estimados mensuales', prefixText: 'S/ '),
          keyboardType: TextInputType.number,
        ),
        TextFormField(
          controller: _gastosCtrl,
          decoration: const InputDecoration(labelText: 'Gastos mensuales', prefixText: 'S/ '),
          keyboardType: TextInputType.number,
        ),
        TextFormField(
          controller: _patrimonioCtrl,
          decoration: const InputDecoration(labelText: 'Patrimonio estimado (opcional)', prefixText: 'S/ '),
          keyboardType: TextInputType.number,
        ),
        TextFormField(
          controller: _destinoCtrl,
          decoration: const InputDecoration(labelText: 'Destino del crédito'),
          maxLines: 2,
          maxLength: 500,
        ),
        DropdownButtonFormField<String>(
          initialValue: _actividadEconomica,
          decoration: const InputDecoration(labelText: 'Actividad económica'),
          items: 'comercio,agricultura,ganaderia,transporte,construccion,manufactura,servicios,otro'.split(',').map((e) {
            return DropdownMenuItem(value: e, child: Text(e[0].toUpperCase() + e.substring(1)));
          }).toList(),
          onChanged: (v) => setState(() => _actividadEconomica = v!),
        ),
      ],
    );
  }

  Widget _paso3() {
    final vm = context.watch<SolicitudViewModel>();
    final sim = vm.simulacion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Condiciones del Crédito', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Monto solicitado', style: TextStyle(color: Colors.grey)),
                Text('S/ ${_monto.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Slider(
                  value: _monto,
                  min: 500, max: 150000, divisions: 298,
                  activeColor: Colors.orange,
                  onChanged: (v) => setState(() {
                    _monto = v;
                    vm.simularCredito(_monto, _plazo);
                  }),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
                  Text('S/ 500', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text('S/ 150,000', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Plazo', style: TextStyle(color: Colors.grey)),
                Text('$_plazo meses', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Slider(
                  value: _plazo.toDouble(), min: 3, max: 60, divisions: 9,
                  activeColor: Colors.orange,
                  onChanged: (v) => setState(() {
                    _plazo = v.round();
                    vm.simularCredito(_monto, _plazo);
                  }),
                ),
                Wrap(
                  spacing: 4,
                  children: [3, 6, 12, 18, 24, 36, 48, 60].map((p) => ChoiceChip(
                    label: Text('$p', style: const TextStyle(fontSize: 11)),
                    selected: _plazo == p,
                    onSelected: (_) => setState(() {
                      _plazo = p;
                      vm.simularCredito(_monto, _plazo);
                    }),
                    selectedColor: Colors.orange.withAlpha(60),
                  )).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _moneda,
                decoration: const InputDecoration(labelText: 'Moneda'),
                items: const [
                  DropdownMenuItem(value: 'PEN', child: Text('Soles (PEN)')),
                  DropdownMenuItem(value: 'USD', child: Text('Dólares (USD)')),
                ],
                onChanged: (v) => setState(() => _moneda = v!),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _tipoCuota,
                decoration: const InputDecoration(labelText: 'Tipo cuota'),
                items: const [
                  DropdownMenuItem(value: 'mensual', child: Text('Mensual')),
                  DropdownMenuItem(value: 'quincenal', child: Text('Quincenal')),
                  DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                ],
                onChanged: (v) => setState(() => _tipoCuota = v!),
              ),
            ),
          ],
        ),
        DropdownButtonFormField<String>(
          initialValue: _garantia,
          decoration: const InputDecoration(labelText: 'Garantía'),
          items: const [
            DropdownMenuItem(value: 'sin_garantia', child: Text('Sin garantía')),
            DropdownMenuItem(value: 'aval', child: Text('Aval')),
            DropdownMenuItem(value: 'hipotecaria', child: Text('Hipotecaria')),
            DropdownMenuItem(value: 'prendaria', child: Text('Prendaria')),
          ],
          onChanged: (v) => setState(() => _garantia = v!),
        ),
        const SizedBox(height: 16),
        if (sim.isNotEmpty) ...[
          const Text('Simulación', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withAlpha(60)),
            ),
            child: Column(
              children: [
                _simRow('Cuota mensual', 'S/ ${sim['cuota'].toStringAsFixed(2)}', Colors.green),
                _simRow('Total a pagar', 'S/ ${sim['total_pagar'].toStringAsFixed(0)}', Colors.orange),
                _simRow('Costo financiero', 'S/ ${sim['costo_financiero'].toStringAsFixed(0)}', Colors.redAccent),
                _simRow('TEA', '${sim['tea'].toStringAsFixed(2)}%', Colors.white70),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _simRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _paso4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Confirmación', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Datos del solicitante', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                _resRow('Nombre', _nombreCtrl.text),
                _resRow('Apellidos', _apellidoCtrl.text),
                _resRow('Documento', _docCtrl.text),
                _resRow('Estado civil', _estadoCivil),
                _resRow('Teléfono', _telefonoCtrl.text),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Datos del negocio', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                _resRow('Negocio', _negocioCtrl.text),
                _resRow('Tipo', _tipoNegocio),
                _resRow('Dirección', _direccionCtrl.text),
                _resRow('Ingresos', 'S/ ${_ingresosCtrl.text}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Condiciones', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                _resRow('Monto', 'S/ ${_monto.toStringAsFixed(0)}'),
                _resRow('Plazo', '$_plazo meses'),
                _resRow('Cuota', 'S/ ${context.watch<SolicitudViewModel>().simulacion['cuota']?.toStringAsFixed(2) ?? '0.00'}'),
                _resRow('Moneda', _moneda),
                _resRow('Garantía', _garantia),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const Icon(Icons.draw, size: 48, color: Colors.grey),
                const Text('Firma digital del cliente',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _abrirFirma,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[700]!),
                    ),
                    child: _firmaFilePath != null
                        ? Center(child: Image.file(File(_firmaFilePath!), height: 80))
                        : const Center(
                            child: Text('Tap para firmar', style: TextStyle(color: Colors.black38)),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  title: const Text('El cliente declara que los datos son veraces *',
                      style: TextStyle(fontSize: 13)),
                  value: _datosVeraces,
                  onChanged: (v) => setState(() => _datosVeraces = v!),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _resRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        border: Border(top: BorderSide(color: Colors.grey[800]!)),
      ),
      child: Row(
        children: [
          if (_paso > 1)
            OutlinedButton(
              onPressed: () => setState(() => _paso--),
              child: const Text('Anterior'),
            ),
          const Spacer(),
          if (_paso < 4)
            ElevatedButton(
              onPressed: () {
                if (_validarPaso()) setState(() => _paso++);
              },
              child: const Text('Siguiente'),
            ),
          if (_paso == 4)
            ElevatedButton.icon(
              icon: _enviando
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: Text(_enviando ? 'Enviando...' : 'Enviar al comité'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: _enviando ? null : _enviar,
            ),
        ],
      ),
    );
  }

  Future<void> _enviar() async {
    if (!_datosVeraces) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe aceptar la declaración de veracidad')),
      );
      return;
    }
    setState(() => _enviando = true);
    final vm = context.read<SolicitudViewModel>();
    final data = _buildData();
    data['paso_alcanzado'] = 4;
    data['datos_veraces'] = true;

    String? id;
    if (_solicitudId != null) {
      await vm.actualizarSolicitud(_solicitudId!, data);
      id = _solicitudId;
    } else {
      id = await vm.guardarSolicitud(data);
    }

    final sid = id;
    if (sid != null && mounted) {
      if (_firmaFilePath != null) {
        final docVm = context.read<DocumentoViewModel>();
        try {
          await docVm.subirDocumento(sid, 'firma_cliente', File(_firmaFilePath!));
        } catch (_) {}
      }
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TransmisionScreen(solicitudId: sid)),
      );
      if (mounted) Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Error al guardar')),
      );
    }
    if (mounted) setState(() => _enviando = false);
  }
}
