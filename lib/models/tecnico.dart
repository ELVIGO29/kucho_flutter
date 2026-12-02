class Tecnico {
  final String idUsuario;
  final String nombre;
  final String? telefono;
  final String? correo;
  final String? tipoDocumento;
  final String? numeroDocumento;
  final String? biografia;
  final bool dniVerificado;
  final bool activo;
  final double promedioCalificacion;
  final int cantidadTrabajos;

  Tecnico({
    required this.idUsuario,
    required this.nombre,
    this.telefono,
    this.correo,
    this.tipoDocumento,
    this.numeroDocumento,
    this.biografia,
    this.dniVerificado = false,
    this.activo = true,
    this.promedioCalificacion = 0.0,
    this.cantidadTrabajos = 0,
  });

  factory Tecnico.fromJson(Map<String, dynamic> json) {
    return Tecnico(
      idUsuario: json['idUsuario'] ?? '',
      nombre: json['nombre'] ?? '',
      telefono: json['telefono'],
      correo: json['correo'],
      tipoDocumento: json['tipoDocumento'],
      numeroDocumento: json['numeroDocumento'],
      biografia: json['biografia'],
      dniVerificado: json['dniVerificado'] ?? false,
      activo: json['activo'] ?? true,
      promedioCalificacion: (json['promedioCalificacion'] != null)
          ? (json['promedioCalificacion'] as num).toDouble()
          : 0.0,
      cantidadTrabajos: json['cantidadTrabajos'] ?? 0,
    );
  }
}
