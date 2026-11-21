// --- AUTENTICACIÓN ---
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

// --- CATEGORÍAS ---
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

// --- SOLICITUDES ---
class Solicitud {
  final String idSolicitud;
  final String descripcion;
  final String distrito;
  final String? referenciaDireccion;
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

// --- TÉCNICOS ---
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

// --- CLIENTE PERFIL ---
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
}

// --- TÉCNICO PERFIL ---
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
}

// --- NEGOCIACIÓN ---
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

// --- BILLETERA ---
class TransaccionBilletera {
  final String idTransaccion;
  final double monto;
  final String tipo;
  final String fecha;
  final String? descripcion;

  TransaccionBilletera({
    required this.idTransaccion,
    required this.monto,
    required this.tipo,
    required this.fecha,
    this.descripcion,
  });

  factory TransaccionBilletera.fromJson(Map<String, dynamic> json) {
    return TransaccionBilletera(
      idTransaccion: json['idTransaccion'] ?? '',
      monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
      tipo: json['tipo'] ?? 'RECARGA',
      fecha: json['fecha'] ?? '',
      descripcion: json['descripcion'],
    );
  }
}

class Billetera {
  final double saldoActual;
  final List<TransaccionBilletera> transacciones;

  Billetera({
    required this.saldoActual,
    required this.transacciones,
  });

  factory Billetera.fromJson(Map<String, dynamic> json) {
    final list = json['transacciones'] as List<dynamic>? ?? [];
    return Billetera(
      saldoActual: (json['saldoActual'] as num?)?.toDouble() ?? 0.0,
      transacciones: list.map((t) => TransaccionBilletera.fromJson(t)).toList(),
    );
  }
}

// --- DASHBOARD ADMIN ---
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
