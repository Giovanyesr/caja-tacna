import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/buro_viewmodel.dart';
import '../../ui/components/ct_widgets.dart';
import '../../ui/theme/app_theme.dart';

class ListasVerificacionScreen extends StatefulWidget {
  final String documento;
  final String? nombreCliente;
  const ListasVerificacionScreen({super.key, required this.documento, this.nombreCliente});

  @override
  State<ListasVerificacionScreen> createState() => _ListasVerificacionScreenState();
}

class _ListasVerificacionScreenState extends State<ListasVerificacionScreen> {
  bool _verificado = false;
  bool? _resultadoLimpio;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BuroViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Verificación de Listas')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _verificado ? _buildResultado() : _buildInicio(vm),
        ),
      ),
    );
  }

  Widget _buildInicio(BuroViewModel vm) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.verified_user, size: 64, color: AppColors.info),
        const SizedBox(height: 16),
        const Text('Verificación de Listas de Restricción',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Cliente: ${widget.nombreCliente ?? widget.documento}',
            style: const TextStyle(color: AppColors.textLight)),
        const SizedBox(height: 24),
        CtGoldButton(
          label: vm.isLoading ? 'Verificando...' : 'VERIFICAR',
          icon: Icons.search,
          isLoading: vm.isLoading,
          onPressed: vm.isLoading ? null : () => _verificar(vm),
        ),
      ],
    );
  }

  Future<void> _verificar(BuroViewModel vm) async {
    final consulta = await vm.consultar(widget.documento, widget.nombreCliente);
    if (mounted) {
      setState(() {
        _verificado = true;
        _resultadoLimpio = consulta != null && !consulta.enListaNegra;
      });
    }
  }

  Widget _buildResultado() {
    final limpio = _resultadoLimpio == true;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          limpio ? Icons.check_circle : Icons.cancel,
          size: 80,
          color: limpio ? AppColors.success : AppColors.error,
        ),
        const SizedBox(height: 16),
        Text(
          limpio ? 'CLIENTE APTO' : 'CLIENTE BLOQUEADO',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: limpio ? AppColors.success : AppColors.error,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          limpio
              ? 'No se encontraron registros en listas de restricción'
              : 'El cliente aparece en listas de inhabilitados del sistema financiero',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textLight),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: Icon(limpio ? Icons.arrow_forward : Icons.block),
            label: Text(limpio ? 'CONTINUAR' : 'ENTENDIDO'),
            style: ElevatedButton.styleFrom(
              backgroundColor: limpio ? AppColors.success : AppColors.error,
            ),
            onPressed: () => Navigator.pop(context, limpio),
          ),
        ),
      ],
    );
  }
}
