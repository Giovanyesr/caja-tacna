import 'dart:math';
import 'package:flutter/material.dart';
import '../../ui/theme/app_theme.dart';

class SimuladorCreditoScreen extends StatefulWidget {
  const SimuladorCreditoScreen({super.key});

  @override
  State<SimuladorCreditoScreen> createState() => _SimuladorCreditoScreenState();
}

class _SimuladorCreditoScreenState extends State<SimuladorCreditoScreen> {
  double _monto = 5000;
  int _plazo = 12;
  double _tea = 35.0;
  bool _mostrarCronograma = false;
  List<Map<String, dynamic>> _cronograma = [];

  double get _tasaMensual => pow(1 + _tea / 100, 1 / 12) - 1;
  double get _cuotaMensual {
    final i = _tasaMensual;
    final n = _plazo;
    if (i == 0) return _monto / n;
    return _monto * (i * pow(1 + i, n)) / (pow(1 + i, n) - 1);
  }
  double get _totalPagar => _cuotaMensual * _plazo;
  double get _totalIntereses => _totalPagar - _monto;

  void _calcular() {
    final i = _tasaMensual;
    final cuota = _cuotaMensual;
    final cronograma = <Map<String, dynamic>>[];
    double saldo = _monto;

    for (int mes = 1; mes <= _plazo; mes++) {
      final interes = saldo * i;
      final amortizacion = cuota - interes;
      saldo -= amortizacion;
      cronograma.add({
        'mes': mes,
        'cuota': cuota,
        'interes': interes,
        'amortizacion': amortizacion,
        'saldo': saldo < 0 ? 0 : saldo,
      });
    }

    setState(() {
      _cronograma = cronograma;
      _mostrarCronograma = true;
    });
  }

  String _fmt(double v) => 'S/ ${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulador de Crédito')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Monto a solicitar', style: TextStyle(fontWeight: FontWeight.bold)),
                    Slider(
                      value: _monto,
                      min: 500,
                      max: 100000,
                      divisions: 199,
                      activeColor: AppColors.primaryRed,
                      label: _monto.toStringAsFixed(0),
                      onChanged: (v) => setState(() { _monto = v; _mostrarCronograma = false; }),
                    ),
                    Text('S/ ${_monto.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryRed)),
                    const SizedBox(height: 16),
                    const Text('Plazo (meses)', style: TextStyle(fontWeight: FontWeight.bold)),
                    Slider(
                      value: _plazo.toDouble(),
                      min: 3,
                      max: 60,
                      divisions: 57,
                      activeColor: AppColors.primaryRed,
                      label: '$_plazo meses',
                      onChanged: (v) => setState(() { _plazo = v.round(); _mostrarCronograma = false; }),
                    ),
                    Text('$_plazo meses', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryRed)),
                    const SizedBox(height: 16),
                    const Text('Tasa (TEA %)', style: TextStyle(fontWeight: FontWeight.bold)),
                    Slider(
                      value: _tea,
                      min: 10,
                      max: 60,
                      divisions: 50,
                      activeColor: AppColors.primaryRed,
                      label: '${_tea.toStringAsFixed(1)}%',
                      onChanged: (v) => setState(() { _tea = v; _mostrarCronograma = false; }),
                    ),
                    Text('${_tea.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryRed)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _calcular,
                        child: const Text('Simular'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_mostrarCronograma) ...[
              const SizedBox(height: 24),
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _resumen('Cuota mensual', _fmt(_cuotaMensual)),
                      const Divider(),
                      _resumen('Total a pagar', _fmt(_totalPagar)),
                      const Divider(),
                      _resumen('Total intereses', _fmt(_totalIntereses), AppColors.primaryRed),
                      const Divider(),
                      _resumen('Tasa mensual', '${(_tasaMensual * 100).toStringAsFixed(2)}%'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Cronograma de pagos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...List.generate(_cronograma.length, (i) {
                final c = _cronograma[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        SizedBox(width: 36, child: Text('${c['mes']}', style: const TextStyle(fontWeight: FontWeight.bold))),
                        Expanded(flex: 2, child: Text(_fmt(c['cuota']), style: const TextStyle(fontSize: 12))),
                        Expanded(child: Text(_fmt(c['interes']), style: const TextStyle(fontSize: 11, color: Colors.grey))),
                        Expanded(child: Text(_fmt(c['amortizacion']), style: const TextStyle(fontSize: 11, color: Colors.green))),
                        Expanded(child: Text(_fmt(c['saldo']), style: const TextStyle(fontSize: 11, color: AppColors.primaryRed))),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resumen(String label, String value, [Color? color]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
