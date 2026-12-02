class Negociacion {
  final String idNegociacion;
  final String idSolicitud;
  final String idTecnico;
  final String nombreTecnico;
  final double precioActual;
  final String ultimoEnOfertar; // 'TECNICO' | 'CLIENTE'
  final String estado; // 'PENDIENTE' | 'ACEPTADA' | 'RECHAZADA'
  final String? fechaActualizacion;

  Negociacion({
    required this.idNegociacion,
    required this.idSolicitud,
    required this.idTecnico,
    required this.nombreTecnico,
    required this.precioActual,
    required this.ultimoEnOfertar,
    required this.estado,
    this.fechaActualizacion,
  });

  factory Negociacion.fromJson(Map<String, dynamic> json) {
    return Negociacion(
      idNegociacion: json['idNegociacion'] ?? '',
      idSolicitud: json['idSolicitud'] ?? '',
      idTecnico: json['idTecnico'] ?? '',
      nombreTecnico: json['nombreTecnico'] ?? 'Técnico',
      precioActual: (json['precioActual'] as num?)?.toDouble() ?? 0.0,
      ultimoEnOfertar: (json['ultimoEnOfertar'] ?? 'TECNICO').toString().toUpperCase(),
      estado: (json['estado'] ?? 'PENDIENTE').toString().toUpperCase(),
      fechaActualizacion: json['fechaActualizacion'],
    );
  }
}
