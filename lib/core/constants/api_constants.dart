class ApiConstants {
  // Para emulador Android estándar el localhost de la máquina es 10.0.2.2
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  // Firebase Firestore REST API
  static const String firestoreActasUrl =
      'https://firestore.googleapis.com/v1/projects/kucho-a24e8/databases/(default)/documents/actas_conformidad';

  // Rutas de Endpoints
  static const String login = '$baseUrl/auth/login';
  static const String registro = '$baseUrl/auth/registro';
  static const String categorias = '$baseUrl/categorias';
  static const String solicitudes = '$baseUrl/solicitudes';
  static const String misSolicitudes = '$baseUrl/solicitudes/mis-solicitudes';
  static const String solicitudesDisponibles = '$baseUrl/solicitudes/disponibles';
  static const String misTrabajos = '$baseUrl/solicitudes/mis-trabajos';
  static const String billetera = '$baseUrl/billetera';
  static const String billeteraRecargar = '$baseUrl/billetera/recargar';
  static const String tecnicos = '$baseUrl/tecnicos';
  static const String clientes = '$baseUrl/clientes';
  static const String negociaciones = '$baseUrl/negociaciones';
  static const String adminStats = '$baseUrl/admin/estadisticas';
  static const String adminSolicitudes = '$baseUrl/admin/solicitudes';
  static const String adminCategorias = '$baseUrl/admin/categorias';
  static const String adminTecnicos = '$baseUrl/admin/tecnicos';
  static const String resenas = '$baseUrl/resenas';
}
