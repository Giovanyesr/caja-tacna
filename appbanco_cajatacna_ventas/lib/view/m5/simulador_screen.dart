import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/solicitud_viewmodel.dart';
import '../../ui/components/ct_widgets.dart';
import '../../ui/theme/app_theme.dart';

class SimuladorScreen extends StatefulWidget {
  const SimuladorScreen({super.key});

  @override
  State<SimuladorScreen> createState() => _SimuladorScreenState();
}

class _SimuladorScreenState extends State<SimuladorScreen> {
  double _monto = 5000;
  int _plazo = 12;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SolicitudViewModel>().simularCredito(_monto, _plazo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitudViewModel>();
    final sim = vm.simulacion;

    return Scaffold(
      appBar: AppBar(title: const Text('Simulador de Crédito')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CtCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Monto solicitado', style: TextStyle(color: AppColors.textLight)),
                const SizedBox(height: 8),
                Text('S/ ${_monto.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                Slider(
                  value: _monto,
                  min: 500,
                  max: 150000,
                  divisions: 298,
                  activeColor: AppColors.primaryRed,
                  onChanged: (v) => setState(() {
                    _monto = v;
                    vm.simularCredito(_monto, _plazo);
                  }),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('S/ 500', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('S/ 150,000', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CtCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Plazo', style: TextStyle(color: AppColors.textLight)),
                const SizedBox(height: 8),
                Text('$_plazo meses',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Slider(
                  value: _plazo.toDouble(),
                  min: 3,
                  max: 60,
                  divisions: 9,
                  activeColor: AppColors.primaryRed,
                  allowedInteraction: SliderInteraction.tapAndSlide,
                  onChanged: (v) => setState(() {
                    _plazo = v.round();
                    vm.simularCredito(_monto, _plazo);
                  }),
                ),
                Wrap(
                  spacing: 4,
                  children: [3, 6, 12, 18, 24, 36, 48, 60].map((p) {
                    final selected = _plazo == p;
                    return ChoiceChip(
                      label: Text('$p', style: const TextStyle(fontSize: 11)),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _plazo = p;
                        vm.simularCredito(_monto, _plazo);
                      }),
                      selectedColor: AppColors.primaryRed.withAlpha(60),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (sim.isNotEmpty) ...[
            _resultCard('Cuota mensual', 'S/ ${sim['cuota'].toStringAsFixed(2)}', AppColors.success),
            const SizedBox(height: 8),
            _resultCard('Total a pagar', 'S/ ${sim['total_pagar'].toStringAsFixed(2)}', AppColors.primaryRed),
            const SizedBox(height: 8),
            _resultCard('Costo financiero', 'S/ ${sim['costo_financiero'].toStringAsFixed(2)}', AppColors.error),
            const SizedBox(height: 8),
            CtCard(
              color: AppColors.surfaceCard,
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  CtStatIndicator(label: 'TEA', value: '${sim['tea'].toStringAsFixed(2)}%', color: AppColors.primaryRed),
                  CtStatIndicator(label: 'TEM', value: '${sim['tem'].toStringAsFixed(2)}%', color: AppColors.primaryRed),
                  CtStatIndicator(label: 'Plazo', value: '$_plazo meses', color: AppColors.textDark),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CtGoldButton(
              label: 'CREAR SOLICITUD CON ESTOS DATOS',
              icon: Icons.add,
              onPressed: () {
                Navigator.pushReplacementNamed(
                  context, '/solicitud/wizard',
                  arguments: {'monto': _monto, 'plazo': _plazo},
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultCard(String label, String value, Color color) {
    return CtCard(
      color: color.withAlpha(20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
