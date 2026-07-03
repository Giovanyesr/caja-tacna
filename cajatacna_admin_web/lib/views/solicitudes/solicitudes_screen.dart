import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/solicitudes_viewmodel.dart';
import '../../widgets/status_badge.dart';
import '../../theme/app_theme.dart';
import 'solicitud_detalle_screen.dart';

class SolicitudesScreen extends StatefulWidget {
  const SolicitudesScreen({super.key});

  @override
  State<SolicitudesScreen> createState() => _SolicitudesScreenState();
}

class _SolicitudesScreenState extends State<SolicitudesScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  String? _selectedFilter;

  static const _estados = [
    null,
    'enviado',
    'recibido_comite',
    'en_evaluacion',
    'aprobado',
    'condicionado',
    'rechazado',
    'desembolsado',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SolicitudesViewModel>().loadSolicitudes();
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
      context.read<SolicitudesViewModel>().nextPage();
    }
  }

  Future<void> _selectDateRange() async {
    final vm = context.read<SolicitudesViewModel>();
    final from = await showDatePicker(
      context: context, initialDate: vm.fechaDesde ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2025), lastDate: DateTime(2030),
    );
    if (from == null) return;
    final to = await showDatePicker(
      context: context, initialDate: vm.fechaHasta ?? DateTime.now(),
      firstDate: from, lastDate: DateTime(2030),
    );
    if (to == null) return;
    vm.setFechaDesde(from);
    vm.setFechaHasta(to);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitudesViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitudes de Crédito')),
      body: Column(
        children: [
          _buildSearchBar(vm),
          _buildFilterBar(vm),
          Expanded(
            child: vm.loading && vm.items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : vm.items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Sin solicitudes', style: TextStyle(color: Colors.grey)),
                            if (vm.busqueda.isNotEmpty || vm.filtroEstado != null || vm.fechaDesde != null) ...[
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
                    : Scrollbar(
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
                            return Card(
                              child: ListTile(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SolicitudDetalleScreen(id: item['id'] as String))),
                                title: Text('${item['nombres'] ?? ''} ${item['apellidos'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${item['numero_expediente'] ?? ''} | DNI: ${item['documento'] ?? ''} | S/ ${(item['monto_solicitado'] as num?)?.toStringAsFixed(2) ?? '0'}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StatusBadge(status: item['estado']?.toString() ?? ''),
                                    const SizedBox(width: 12),
                                    Text('${item['plazo_meses'] ?? ''} meses', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                                isThreeLine: false,
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(SolicitudesViewModel vm) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por DNI, expediente o nombre...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); vm.setBusqueda(''); })
                    : null,
                isDense: true,
              ),
              onSubmitted: (v) => vm.setBusqueda(v),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.date_range, color: vm.fechaDesde != null ? AppColors.primaryRed : null),
            onPressed: _selectDateRange,
            tooltip: 'Filtrar por fecha',
          ),
          if (vm.busqueda.isNotEmpty || vm.filtroEstado != null || vm.fechaDesde != null)
            IconButton(icon: const Icon(Icons.clear_all), onPressed: () { _searchCtrl.clear(); vm.limpiarFiltros(); }, tooltip: 'Limpiar filtros'),
        ],
      ),
    );
  }

  Widget _buildFilterBar(SolicitudesViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 4)]),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _estados.map((e) {
            final isSelected = _selectedFilter == e;
            final label = e == null ? 'Todos' : AppColors.estadoLabel(e);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : null)),
                selected: isSelected,
                onSelected: (_) {
                  setState(() => _selectedFilter = e);
                  vm.setFiltro(e);
                },
                selectedColor: AppColors.primaryRed,
                checkmarkColor: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
