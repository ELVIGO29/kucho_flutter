class Solicitud {
  final String idSolicitud;
  final String descripcion;
  final String distrito;
  final String? referenciaDireccion;
  final double? latitud;
  final double? longitud;
  final String estado;
  final double? precioPactado;
  final String fechaCreacion;
  final String idCliente;
  final String? nombreCliente;
  final String? telefonoCliente;
  final String? idTecnico;
  final String? nombreTecnico;
  final String? telefonoTecnico;
  final String nombreCategoria;
  final int? puntuacionResena;
  final String? comentarioResena;

  Solicitud({
    required this.idSolicitud,
    required this.descripcion,
    required this.distrito,
    this.referenciaDireccion,
    this.latitud,
    this.longitud,
    required this.estado,
    this.precioPactado,
    required this.fechaCreacion,
    required this.idCliente,
    this.nombreCliente,
    this.telefonoCliente,
    this.idTecnico,
    this.nombreTecnico,
    this.telefonoTecnico,
    required this.nombreCategoria,
    this.puntuacionResena,
    this.comentarioResena,
  });

  factory Solicitud.fromJson(Map<String, dynamic> json) {
    return Solicitud(
      idSolicitud: json['idSolicitud'] ?? '',
      descripcion: json['descripcion'] ?? '',
      distrito: json['distrito'] ?? 'Trujillo',
      referenciaDireccion: json['referenciaDireccion'],
      latitud: json['latitud'] != null ? (json['latitud'] as num).toDouble() : null,
      longitud: json['longitud'] != null ? (json['longitud'] as num).toDouble() : null,
      estado: (json['estado'] ?? 'PENDIENTE').toString().toUpperCase(),
      precioPactado: json['precioPactado'] != null ? (json['precioPactado'] as num).toDouble() : null,
      fechaCreacion: json['fechaCreacion'] ?? '',
      idCliente: json['idCliente'] ?? '',
      nombreCliente: json['nombreCliente'],
      telefonoCliente: json['telefonoCliente'],
      idTecnico: json['idTecnico'],
      nombreTecnico: json['nombreTecnico'],
      telefonoTecnico: json['telefonoTecnico'],
      nombreCategoria: json['nombreCategoria'] ?? 'Servicio General',
      puntuacionResena: json['puntuacionResena'],
      comentarioResena: json['comentarioResena'],
    );
  }
}
