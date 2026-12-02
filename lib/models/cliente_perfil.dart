class ClientePerfil {
  final String idUsuario;
  final String nombre;
  final String? telefono;
  final String? correo;
  final String? distrito;
  final String? tipoDocumento;
  final String? numeroDocumento;

  ClientePerfil({
    required this.idUsuario,
    required this.nombre,
    this.telefono,
    this.correo,
    this.distrito,
    this.tipoDocumento,
    this.numeroDocumento,
  });

  factory ClientePerfil.fromJson(Map<String, dynamic> json) {
    return ClientePerfil(
      idUsuario: json['idUsuario'] ?? '',
      nombre: json['nombre'] ?? '',
      telefono: json['telefono'],
      correo: json['correo'],
      distrito: json['distrito'],
      tipoDocumento: json['tipoDocumento'],
      numeroDocumento: json['numeroDocumento'],
    );
  }

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'correo': correo,
        'distrito': distrito,
        'tipoDocumento': tipoDocumento,
        'numeroDocumento': numeroDocumento,
      };
}
