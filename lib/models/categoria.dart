class Categoria {
  final String idCategoria;
  final String nombre;
  final String? slug;
  final String? icono;
  final bool activo;

  Categoria({
    required this.idCategoria,
    required this.nombre,
    this.slug,
    this.icono,
    this.activo = true,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      idCategoria: json['idCategoria'] ?? '',
      nombre: json['nombre'] ?? '',
      slug: json['slug'],
      icono: json['icono'],
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'slug': slug,
        'icono': icono,
      };
}
