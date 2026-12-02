class DashboardStats {
  final int totalTecnicosActivos;
  final int totalClientesRegistrados;
  final int solicitudesActivas;
  final int solicitudesFinalizadas;
  final double calificacionPromedio;
  final double totalRecaudado;

  DashboardStats({
    required this.totalTecnicosActivos,
    required this.totalClientesRegistrados,
    required this.solicitudesActivas,
    required this.solicitudesFinalizadas,
    required this.calificacionPromedio,
    required this.totalRecaudado,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalTecnicosActivos: json['totalTecnicosActivos'] ?? 0,
      totalClientesRegistrados: json['totalClientesRegistrados'] ?? 0,
      solicitudesActivas: json['solicitudesActivas'] ?? 0,
      solicitudesFinalizadas: json['solicitudesFinalizadas'] ?? 0,
      calificacionPromedio: (json['calificacionPromedio'] as num?)?.toDouble() ?? 0.0,
      totalRecaudado: (json['totalRecaudado'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
