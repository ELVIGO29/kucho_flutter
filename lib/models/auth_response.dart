class AuthResponse {
  final String token;
  final String tipo;
  final String idUsuario;
  final String? nombre;
  final String rol;
  final int expiraEn;

  AuthResponse({
    required this.token,
    this.tipo = "Bearer",
    required this.idUsuario,
    this.nombre,
    required this.rol,
    required this.expiraEn,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      tipo: json['tipo'] ?? 'Bearer',
      idUsuario: json['idUsuario'] ?? '',
      nombre: json['nombre'],
      rol: (json['rol'] ?? 'CLIENTE').toString().toUpperCase(),
      expiraEn: json['expiraEn'] ?? 0,
    );
  }
}
