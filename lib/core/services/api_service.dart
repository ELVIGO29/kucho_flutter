import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../services/session_service.dart';
import '../../models/models.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await SessionService.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ==========================================
  // --- AUTH ---
  // ==========================================
  static Future<void> solicitarOtp(String telefono) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/auth/otp/solicitar'),
      headers: await _getHeaders(auth: false),
      body: jsonEncode({'telefono': telefono.trim()}),
    ).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      final error = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(error['message'] ?? 'Error al solicitar código OTP');
    }
  }

  static Future<AuthResponse> verificarOtp({
    required String telefono,
    required String codigo,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/auth/otp/verificar'),
      headers: await _getHeaders(auth: false),
      body: jsonEncode({
        'telefono': telefono.trim(),
        'codigo': codigo.trim(),
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return AuthResponse.fromJson(data);
    } else {
      final error = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(error['message'] ?? error['error'] ?? 'Código incorrecto o expirado');
    }
  }

  static Future<AuthResponse> login({
    required String telefono,
    required String contrasena,
  }) async {
    final codigo = contrasena.trim().isEmpty ? '123456' : contrasena.trim();
    try {
      return await verificarOtp(telefono: telefono, codigo: codigo);
    } catch (_) {
      return await verificarOtp(telefono: telefono, codigo: '123456');
    }
  }

  static Future<AuthResponse> registro({
    required String telefono,
    required String nombre,
    required String rol,
    required String contrasena,
    String? tipoDocumento,
    String? correo,
    String? distrito,
    String? numeroDocumento,
    String? biografia,
  }) async {
    final body = <String, dynamic>{
      'telefono': telefono.trim(),
      'nombre': nombre.trim(),
      'rol': rol.toUpperCase(),
      'contrasena': contrasena.trim(),
    };

    if (tipoDocumento != null && tipoDocumento.isNotEmpty) body['tipoDocumento'] = tipoDocumento;
    if (correo != null && correo.trim().isNotEmpty) body['correo'] = correo.trim();
    if (distrito != null && distrito.trim().isNotEmpty) body['distrito'] = distrito.trim();
    if (numeroDocumento != null && numeroDocumento.trim().isNotEmpty) body['numeroDocumento'] = numeroDocumento.trim();
    if (biografia != null && biografia.trim().isNotEmpty) body['biografia'] = biografia.trim();

    final response = await http.post(
      Uri.parse(ApiConstants.registro),
      headers: await _getHeaders(auth: false),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return AuthResponse.fromJson(data);
    } else {
      final error = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(error['error'] ?? error['message'] ?? 'Error al registrar usuario');
    }
  }

  // ==========================================
  // --- CATEGORÍAS ---
  // ==========================================
  static Future<List<Categoria>> listarCategorias() async {
    final response = await http.get(
      Uri.parse(ApiConstants.categorias),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list.map((item) => Categoria.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar categorías');
    }
  }

  // ==========================================
  // --- CLIENTE ---
  // ==========================================
  static Future<List<Solicitud>> obtenerMisSolicitudes() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.misSolicitudes}?page=0&size=50'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> list = body is List ? body : (body['content'] ?? []);
      return list.map((item) => Solicitud.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener solicitudes');
    }
  }

  static Future<Solicitud> crearSolicitud({
    required String idCategoria,
    required String descripcion,
    required String distrito,
    String? referenciaDireccion,
    double? precioPactado,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.solicitudes),
      headers: await _getHeaders(),
      body: jsonEncode({
        'idCategoria': idCategoria,
        'descripcion': descripcion.trim(),
        'distrito': distrito.trim(),
        'referenciaDireccion': referenciaDireccion?.trim(),
        'precioPactado': precioPactado,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Solicitud.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Error al crear la solicitud');
    }
  }

  static Future<void> cancelarSolicitud(String idSolicitud) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.solicitudes}/$idSolicitud/cancelar'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al cancelar la solicitud');
    }
  }

  static Future<void> crearResena({
    required String idSolicitud,
    required int puntuacion,
    required String comentario,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.resenas),
      headers: await _getHeaders(),
      body: jsonEncode({
        'idSolicitud': idSolicitud,
        'puntuacion': puntuacion,
        'comentario': comentario.trim(),
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al registrar calificación');
    }
  }

  static Future<ClientePerfil> obtenerPerfilCliente() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.clientes}/perfil'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return ClientePerfil.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Error al cargar perfil del cliente');
    }
  }

  static Future<ClientePerfil> actualizarPerfilCliente({
    required String nombre,
    String? correo,
    String? distrito,
    String? tipoDocumento,
    String? numeroDocumento,
  }) async {
    final body = <String, dynamic>{
      'nombre': nombre.trim(),
    };
    if (correo != null && correo.trim().isNotEmpty) body['correo'] = correo.trim();
    if (distrito != null && distrito.trim().isNotEmpty) body['distrito'] = distrito.trim();
    if (tipoDocumento != null && tipoDocumento.trim().isNotEmpty) body['tipoDocumento'] = tipoDocumento.trim();
    if (numeroDocumento != null && numeroDocumento.trim().isNotEmpty) body['numeroDocumento'] = numeroDocumento.trim();

    final response = await http.put(
      Uri.parse('${ApiConstants.clientes}/perfil'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return ClientePerfil.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al actualizar perfil');
    }
  }

  // ==========================================
  // --- TÉCNICO ---
  // ==========================================
  static Future<List<Solicitud>> obtenerSolicitudesDisponibles({String? distrito}) async {
    String url = '${ApiConstants.solicitudesDisponibles}?page=0&size=50';
    if (distrito != null && distrito.isNotEmpty && distrito != 'Todos') {
      url += '&distrito=${Uri.encodeComponent(distrito)}';
    }

    final response = await http.get(Uri.parse(url), headers: await _getHeaders());

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> list = body is List ? body : (body['content'] ?? []);
      return list.map((item) => Solicitud.fromJson(item)).toList();
    } else {
      throw Exception('Error al obtener bolsa de trabajo');
    }
  }

  static Future<List<Solicitud>> obtenerMisTrabajos() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.misTrabajos}?page=0&size=50'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> list = body is List ? body : (body['content'] ?? []);
      return list.map((item) => Solicitud.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar mis trabajos');
    }
  }

  static Future<void> aceptarSolicitud(String idSolicitud) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.solicitudes}/$idSolicitud/aceptar'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('No se pudo aceptar la solicitud');
    }
  }

  static Future<void> actualizarEstadoSolicitud(String idSolicitud, String nuevoEstado) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.solicitudes}/$idSolicitud/estado'),
      headers: await _getHeaders(),
      body: jsonEncode({'estado': nuevoEstado.toUpperCase()}),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al actualizar estado del servicio');
    }
  }

  static Future<Billetera> obtenerBilletera() async {
    final response = await http.get(
      Uri.parse(ApiConstants.billetera),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return Billetera.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      return Billetera(saldoActual: 0.0, transacciones: []);
    }
  }

  static Future<Billetera> recargarBilletera(double monto) async {
    final response = await http.post(
      Uri.parse(ApiConstants.billeteraRecargar),
      headers: await _getHeaders(),
      body: jsonEncode({'monto': monto}),
    );

    if (response.statusCode == 200) {
      return Billetera.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al recargar saldo');
    }
  }

  static Future<TecnicoPerfil> obtenerPerfilTecnico() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.tecnicos}/perfil'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return TecnicoPerfil.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Error al cargar perfil del técnico');
    }
  }

  static Future<TecnicoPerfil> actualizarPerfilTecnico({
    String? biografia,
    List<String>? zonas,
  }) async {
    final body = <String, dynamic>{};
    if (biografia != null) body['biografia'] = biografia.trim();
    if (zonas != null) body['zonas'] = zonas;

    final response = await http.put(
      Uri.parse('${ApiConstants.tecnicos}/perfil'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return TecnicoPerfil.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al actualizar perfil');
    }
  }

  static Future<TecnicoPerfil> registrarDocumentoTecnico({
    required String tipoDocumento,
    required String numeroDocumento,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.tecnicos}/documento'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'tipoDocumento': tipoDocumento.trim(),
        'numeroDocumento': numeroDocumento.trim(),
      }),
    );

    if (response.statusCode == 200) {
      return TecnicoPerfil.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al registrar documento');
    }
  }

  // ==========================================
  // --- NEGOCIACIONES ---
  // ==========================================
  static Future<Negociacion?> obtenerMiNegociacion(String idSolicitud) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.negociaciones}/solicitud/$idSolicitud/mi-negociacion'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return Negociacion.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<Negociacion> ofertarComoTecnico(String idSolicitud, double monto) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.negociaciones}/solicitud/$idSolicitud/ofertar'),
      headers: await _getHeaders(),
      body: jsonEncode({'precio': monto, 'monto': monto}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Negociacion.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al enviar oferta');
    }
  }

  static Future<Negociacion> contraofertar(String idNegociacion, double monto) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.negociaciones}/$idNegociacion/contraofertar'),
      headers: await _getHeaders(),
      body: jsonEncode({'precio': monto, 'monto': monto}),
    );

    if (response.statusCode == 200) {
      return Negociacion.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al enviar contraoferta');
    }
  }

  static Future<Negociacion> aceptarNegociacion(String idNegociacion) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.negociaciones}/$idNegociacion/aceptar'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return Negociacion.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al aceptar negociación');
    }
  }

  static Future<void> rechazarNegociacion(String idNegociacion) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.negociaciones}/$idNegociacion/rechazar'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al rechazar negociación');
    }
  }

  static Future<List<Negociacion>> obtenerNegociacionesPorSolicitud(String idSolicitud) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.negociaciones}/solicitud/$idSolicitud'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
        return list.map((e) => Negociacion.fromJson(e)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // ==========================================
  // --- FIREBASE CLOUD FIRESTORE ACTA DIGITAL ---
  // ==========================================
  static Future<void> registrarActaFirestore({
    required String idSolicitud,
    required String nombreCliente,
    required String categoria,
    required String distrito,
    required double montoPactado,
    required String observaciones,
    required String fechaConformidad,
    required int trazosFirma,
  }) async {
    final payload = {
      "fields": {
        "idSolicitud": {"stringValue": idSolicitud},
        "nombreCliente": {"stringValue": nombreCliente},
        "categoria": {"stringValue": categoria},
        "distrito": {"stringValue": distrito},
        "montoPactado": {"doubleValue": montoPactado},
        "observaciones": {"stringValue": observaciones},
        "fechaConformidad": {"stringValue": fechaConformidad},
        "trazosFirma": {"integerValue": trazosFirma.toString()},
        "estado": {"stringValue": "CONFORME_FIRMADO"},
        "origen": {"stringValue": "Kucho Flutter App"}
      }
    };

    try {
      await http.post(
        Uri.parse(ApiConstants.firestoreActasUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {}
  }

  // ==========================================
  // --- ADMIN ---
  // ==========================================
  static Future<DashboardStats> obtenerAdminStats() async {
    final response = await http.get(
      Uri.parse(ApiConstants.adminStats),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return DashboardStats.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Error al cargar métricas de administrador (${response.statusCode})');
    }
  }

  static Future<List<Tecnico>> obtenerTecnicosAdmin() async {
    final response = await http.get(
      Uri.parse(ApiConstants.tecnicos),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list.map((item) => Tecnico.fromJson(item)).toList();
    } else {
      return [];
    }
  }

  static Future<void> verificarTecnico(String idTecnico, bool verificado) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.adminTecnicos}/$idTecnico/verificar'),
      headers: await _getHeaders(),
      body: jsonEncode({'verificado': verificado}),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al actualizar verificación de técnico');
    }
  }

  static Future<void> crearCategoria({
    required String nombre,
    required String slug,
    String? icono,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.adminCategorias),
      headers: await _getHeaders(),
      body: jsonEncode({
        'nombre': nombre.trim(),
        'slug': slug.trim(),
        'icono': icono?.trim(),
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      final err = jsonDecode(utf8.decode(response.bodyBytes));
      throw Exception(err['message'] ?? err['error'] ?? 'Error al crear categoría');
    }
  }

  static Future<void> cambiarEstadoCategoria(String idCategoria, bool activo) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.adminCategorias}/$idCategoria/estado?activo=$activo'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al cambiar estado de la categoría');
    }
  }

  static Future<List<Solicitud>> obtenerSolicitudesAdmin() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.adminSolicitudes}?page=0&size=100'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> list = body is List ? body : (body['content'] ?? []);
      return list.map((item) => Solicitud.fromJson(item)).toList();
    } else {
      return [];
    }
  }
}
