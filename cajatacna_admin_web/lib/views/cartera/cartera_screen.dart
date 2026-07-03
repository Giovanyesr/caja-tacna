import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cartera_viewmodel.dart';
import '../../theme/app_theme.dart';

class CarteraScreen extends StatefulWidget {
  const CarteraScreen({super.key});

  @override
  State<CarteraScreen> createState() => _CarteraScreenState();
}

class _CarteraScreenState extends State<CarteraScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();

  static const _rangos = <String, (int?, int?)>{
    'Todos': (null, null),
    '0-30 días': (0, 30),
    '31-60 días': (31, 60),
    '61-90 días': (61, 90),
    '90+ días': (91, null),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarteraViewModel>().loadCartera();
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
      context.read<CarteraViewModel>().nextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarteraViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cartera Vencida')),
      body: Column(
        children: [
          _buildSearchBar(vm),
          _buildFilterChips(vm),
          if (vm.items.isNotEmpty) _buildTotalsBar(vm),
          Expanded(
            child: vm.loading && vm.items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : vm.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(vm.error!, style: const TextStyle(color: Colors.grey)),
                            const SizedBox(height: 16),
                            ElevatedButton(onPressed: () => vm.loadCartera(), child: const Text('Reintentar')),
                          ],
                        ),
                      )
                    : vm.items.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Sin cartera vencida', style: TextStyle(color: Colors.grey)),
                                if (vm.busqueda.isNotEmpty || vm.diasMin != null) ...[
                                  const SizedBox(height: 12),
                                  TextButton.icon(
                                    onPressed: () { _searchCtrl.clear(); vm.limpiarFiltros(); },
                                    icon: const Icon(Icons.clear_all),
                                    label: const Text('Limpiar filtros'),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => vm.loadCartera(),
                            child: Scrollbar(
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
                                  final pc = item['perfiles_clientes'] as Map<String, dynamic>?;
                                  final esMoroso = ((item['dias_mora'] as int?) ?? 0) > 60;
                                  return Card(
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: (esMoroso ? AppColors.danger : AppColors.warning).withAlpha(26),
                                        child: Icon(Icons.warning, color: esMoroso ? AppColors.danger : AppColors.warning),
                                      ),
                                      title: Text(pc?['nombres']?.toString() ?? item['nombre_cliente']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                                      subtitle: Text('DNI: ${pc?['dni']?.toString() ?? item['documento']?.toString() ?? ''} | Mora: ${item['dias_mora'] ?? 0} días'),
                                      trailing: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text('S/ ${(item['saldo_vencido'] as num?)?.toStringAsFixed(2) ?? '0'}', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.danger)),
                                          Text('Deuda: S/ ${(item['monto_original'] as num?)?.toStringAsFixed(2) ?? '0'}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(CarteraViewModel vm) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      color: Colors.white,
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Buscar por nombre o DNI...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); vm.setBusqueda(''); })
              : null,
          isDense: true,
        ),
        onSubmitted: (v) => vm.setBusqueda(v),
      ),
    );
  }

  Widget _buildFilterChips(CarteraViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _rangos.entries.map((e) {
            final selected = vm.diasMin == e.value.$1 && vm.diasMax == e.value.$2;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(e.key, style: TextStyle(fontSize: 12, color: selected ? Colors.white : null)),
                selected: selected,
                onSelected: (_) => vm.setDiasRango(e.value.$1, e.value.$2),
                selectedColor: AppColors.primaryRed,
                checkmarkColor: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTotalsBar(CarteraViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          _totalItem('Saldo Vencido', 'S/ ${vm.totalSaldoVencido.toStringAsFixed(0)}', AppColors.danger),
          _totalItem('Deuda Total', 'S/ ${vm.totalMontoOriginal.toStringAsFixed(0)}', Colors.grey.shade700),
          _totalItem('Mora Prom.', '${vm.moraPromedio.toStringAsFixed(0)} días', AppColors.warning),
          _totalItem('Clientes', '${vm.items.length}', AppColors.info),
        ],
      ),
    );
  }

  Widget _totalItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}
