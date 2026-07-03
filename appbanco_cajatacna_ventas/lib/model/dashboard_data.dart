class DashboardData {
  final List<EmbudoItem> embudo;
  final UsuariosStats usuarios;
  final ScoringStats scoring;
  final List<TendenciaItem> tendencia;
  final AsesorInfo asesor;
  final int? alertasNoLeidas;

  DashboardData({
    required this.embudo, required this.usuarios,
    required this.scoring, required this.tendencia,
    required this.asesor, this.alertasNoLeidas,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      embudo: (json['embudo'] as List)
          .map((e) => EmbudoItem.fromJson(e))
          .toList(),
      usuarios: UsuariosStats.fromJson(json['usuarios']),
      scoring: ScoringStats.fromJson(json['scoring']),
      tendencia: (json['tendencia'] as List)
          .map((e) => TendenciaItem.fromJson(e))
          .toList(),
      asesor: AsesorInfo.fromJson(json['asesor']),
      alertasNoLeidas: json['alertas_no_leidas'] != null
          ? int.tryParse(json['alertas_no_leidas'].toString())
          : null,
    );
  }
}

class EmbudoItem {
  final String asesor;
  final int fichasTotal;
  final int completadas;
  final int sincronizadas;
  final int preAprobados;
  final int aprobados;
  final int desembolsados;
  final double montoDesembolsado;

  EmbudoItem({
    required this.asesor, required this.fichasTotal, required this.completadas,
    required this.sincronizadas, required this.preAprobados,
    required this.aprobados, required this.desembolsados,
    required this.montoDesembolsado,
  });

  factory EmbudoItem.fromJson(Map<String, dynamic> json) {
    return EmbudoItem(
      asesor: json['asesor'] as String? ?? '',
      fichasTotal: int.tryParse(json['fichas_total']?.toString() ?? '0') ?? 0,
      completadas: int.tryParse(json['completadas']?.toString() ?? '0') ?? 0,
      sincronizadas: int.tryParse(json['sincronizadas']?.toString() ?? '0') ?? 0,
      preAprobados: int.tryParse(json['pre_aprobados']?.toString() ?? '0') ?? 0,
      aprobados: int.tryParse(json['aprobados']?.toString() ?? '0') ?? 0,
      desembolsados: int.tryParse(json['desembolsados']?.toString() ?? '0') ?? 0,
      montoDesembolsado: double.tryParse(json['monto_desembolsado']?.toString() ?? '0') ?? 0,
    );
  }
}

class UsuariosStats {
  final int totalUsuarios;
  final int totalClientes;
  final int totalAsesores;

  UsuariosStats({
    required this.totalUsuarios, required this.totalClientes,
    required this.totalAsesores,
  });

  factory UsuariosStats.fromJson(Map<String, dynamic> json) {
    return UsuariosStats(
      totalUsuarios: int.tryParse(json['total_usuarios']?.toString() ?? '0') ?? 0,
      totalClientes: int.tryParse(json['total_clientes']?.toString() ?? '0') ?? 0,
      totalAsesores: int.tryParse(json['total_asesores']?.toString() ?? '0') ?? 0,
    );
  }
}

class ScoringStats {
  final double scorePromedio;
  final int clientesPremium;
  final int clientesRiesgo;

  ScoringStats({
    required this.scorePromedio, required this.clientesPremium,
    required this.clientesRiesgo,
  });

  factory ScoringStats.fromJson(Map<String, dynamic> json) {
    return ScoringStats(
      scorePromedio: double.tryParse(json['score_promedio']?.toString() ?? '0') ?? 0,
      clientesPremium: int.tryParse(json['clientes_premium']?.toString() ?? '0') ?? 0,
      clientesRiesgo: int.tryParse(json['clientes_riesgo']?.toString() ?? '0') ?? 0,
    );
  }
}

class TendenciaItem {
  final String mes;
  final int fichas;

  TendenciaItem({required this.mes, required this.fichas});

  factory TendenciaItem.fromJson(Map<String, dynamic> json) {
    return TendenciaItem(
      mes: json['mes'] as String? ?? '',
      fichas: int.tryParse(json['fichas']?.toString() ?? '0') ?? 0,
    );
  }
}

class AsesorInfo {
  final String id;
  final String nombre;
  final String? codigo;
  final String rol;

  AsesorInfo({
    required this.id, required this.nombre, this.codigo, required this.rol,
  });

  factory AsesorInfo.fromJson(Map<String, dynamic> json) {
    return AsesorInfo(
      id: json['id'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      codigo: json['codigo'] as String?,
      rol: json['rol'] as String? ?? '',
    );
  }
}
