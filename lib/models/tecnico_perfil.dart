class TecnicoPerfil {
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
  final List<String> categorias;
  final List<String> zonas;

  TecnicoPerfil({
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
    this.categorias = const [],
    this.zonas = const [],
  });

  factory TecnicoPerfil.fromJson(Map<String, dynamic> json) {
    final cats = (json['categorias'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
    final zons = (json['zonas'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
    return TecnicoPerfil(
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
      categorias: cats,
      zonas: zons,
    );
  }

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'correo': correo,
        'tipoDocumento': tipoDocumento,
        'numeroDocumento': numeroDocumento,
        'biografia': biografia,
        'categorias': categorias,
        'zonas': zonas,
      };
}
