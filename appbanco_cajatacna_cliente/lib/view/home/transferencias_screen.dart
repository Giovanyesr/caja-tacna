import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../viewmodel/home_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class TransferenciasScreen extends StatefulWidget {
  const TransferenciasScreen({super.key});

  @override
  State<TransferenciasScreen> createState() => _TransferenciasScreenState();
}

class _TransferenciasScreenState extends State<TransferenciasScreen> {
  List<Map<String, dynamic>> _transferencias = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<SupabaseService>();
      final data = await api.getHistorialTransferencias();
      if (mounted) setState(() { _transferencias = data; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  IconData _iconoTipo(String tipo) {
    switch (tipo) {
      case 'propia': return Icons.swap_horiz;
      case 'terceros': return Icons.person;
      case 'interbancaria': return Icons.account_balance;
      default: return Icons.swap_horiz;
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'exitoso': return Colors.green;
      case 'fallido': return AppColors.primaryRed;
      case 'pendiente': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuentas = context.watch<HomeViewModel>().cuentas;

    return Scaffold(
      appBar: AppBar(title: const Text('Transferencias')),
      floatingActionButton: cuentas.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: AppColors.primaryRed,
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => _NuevaTransferenciaScreen(cuentas: cuentas),
              )).then((_) => _load()),
              child: const Icon(Icons.add),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _transferencias.isEmpty
              ? const Center(child: Text('Sin transferencias realizadas', style: TextStyle(color: Colors.grey)))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _transferencias.length,
                    itemBuilder: (_, i) {
                      final t = _transferencias[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryRed.withAlpha(26),
                            child: Icon(_iconoTipo(t['tipo'] as String? ?? ''), color: AppColors.primaryRed),
                          ),
                          title: Text('S/ ${(t['monto'] as num?)?.toStringAsFixed(2) ?? '0'}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${t['cuenta_destino'] ?? ''} • ${t['tipo'] ?? ''}'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _colorEstado(t['estado'] as String? ?? '').withAlpha(26),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(t['estado'] as String? ?? '',
                                style: TextStyle(fontSize: 11, color: _colorEstado(t['estado'] as String? ?? ''))),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _NuevaTransferenciaScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cuentas;
  const _NuevaTransferenciaScreen({required this.cuentas});

  @override
  State<_NuevaTransferenciaScreen> createState() => _NuevaTransferenciaScreenState();
}

class _NuevaTransferenciaScreenState extends State<_NuevaTransferenciaScreen> {
  final _destinoCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _cuentaOrigenId = '';
  bool _enviando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.cuentas.isNotEmpty) _cuentaOrigenId = widget.cuentas[0]['id'] as String? ?? '';
  }

  @override
  void dispose() {
    _destinoCtrl.dispose();
    _montoCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_cuentaOrigenId.isEmpty || _destinoCtrl.text.isEmpty || _montoCtrl.text.isEmpty) {
      setState(() => _error = 'Completa todos los campos');
      return;
    }
    final monto = double.tryParse(_montoCtrl.text);
    if (monto == null || monto <= 0) {
      setState(() => _error = 'Monto inválido');
      return;
    }
    setState(() { _enviando = true; _error = null; });
    try {
      final result = await context.read<SupabaseService>().realizarTransferencia(
        _cuentaOrigenId, _destinoCtrl.text, monto, descripcion: _descCtrl.text,
      );
      if (result['success'] == true && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transferencia exitosa'), backgroundColor: Colors.green));
      } else if (mounted) {
        setState(() { _error = result['error'] as String? ?? 'Error al transferir'; _enviando = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _error = 'Error de conexión'; _enviando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Transferencia')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _cuentaOrigenId.isNotEmpty ? _cuentaOrigenId : null,
              decoration: const InputDecoration(labelText: 'Cuenta origen'),
              items: widget.cuentas.map((c) => DropdownMenuItem(
                value: c['id'] as String? ?? '',
                child: Text('${c['numero_cuenta']} - S/ ${(c['saldo'] as num?)?.toStringAsFixed(2) ?? '0'}'),
              )).toList(),
              onChanged: (v) => setState(() => _cuentaOrigenId = v ?? ''),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _destinoCtrl,
              decoration: const InputDecoration(labelText: 'N° cuenta destino'),
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montoCtrl,
              decoration: const InputDecoration(labelText: 'Monto S/'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
            ),
            if (_error != null) Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_error!, style: const TextStyle(color: AppColors.primaryRed)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _enviando ? null : _enviar,
                child: _enviando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Transferir'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
