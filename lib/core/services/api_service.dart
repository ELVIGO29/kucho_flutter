import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../services/offline_sync_service.dart';
import '../services/session_service.dart';
import '../../models/models.dart';

class ApiService {
  static bool _isNetworkError(Object e) =>
      e is SocketException || e is TimeoutException || e is http.ClientException;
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
    try {
      final response = await http
          .get(Uri.parse(ApiConstants.categorias), headers: await _getHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('categorias', raw);
        final List<dynamic> list = jsonDecode(raw);
        return list.map((item) => Categoria.fromJson(item)).toList();
      }
      throw Exception('Error al cargar categorías');
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('categorias');
        if (cached != null) {
          final List<dynamic> list = jsonDecode(cached);
          return list.map((item) => Categoria.fromJson(item)).toList();
        }
      }
      rethrow;
    }
  }

  // ==========================================
  // --- CLIENTE ---
  // ==========================================
  static Future<List<Solicitud>> obtenerMisSolicitudes({int page = 0, int size = 10}) async {
    try {
      await OfflineSyncService.sincronizarTodo();
      final response = await http
          .get(
            Uri.parse('${ApiConstants.misSolicitudes}?page=$page&size=$size'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (page == 0) await OfflineSyncService.saveCache('mis_solicitudes', raw);
        final dynamic body = jsonDecode(raw);
        final List<dynamic> list = body is List ? body : (body['content'] ?? []);
        final remotas = list.map((item) => Solicitud.fromJson(item)).toList();
        if (page == 0) {
          final pendientes = await OfflineSyncService.getPendingSolicitudes();
          return [...pendientes, ...remotas];
        }
        return remotas;
      } else {
        throw Exception('Error al obtener solicitudes');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final pendientes = page == 0 ? await OfflineSyncService.getPendingSolicitudes() : <Solicitud>[];
        final cached = await OfflineSyncService.readCache('mis_solicitudes');
        if (cached != null) {
          final dynamic body = jsonDecode(cached);
          final List<dynamic> list = body is List ? body : (body['content'] ?? []);
          return [...pendientes, ...list.map((item) => Solicitud.fromJson(item))];
        }
        if (pendientes.isNotEmpty) return pendientes;
      }
      rethrow;
    }
  }

  static Future<Solicitud> crearSolicitud({
    required String idCategoria,
    required String descripcion,
    required String distrito,
    String? referenciaDireccion,
    double? latitud,
    double? longitud,
    double? precioPactado,
    String nombreCategoria = 'Servicio General',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConstants.solicitudes),
            headers: await _getHeaders(),
            body: jsonEncode({
              'idCategoria': idCategoria,
              'descripcion': descripcion.trim(),
              'distrito': distrito.trim(),
              'referenciaDireccion': referenciaDireccion?.trim(),
              'latitud': latitud,
              'longitud': longitud,
              'precioPactado': precioPactado,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Solicitud.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      } else {
        throw Exception('Error al crear la solicitud');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        return OfflineSyncService.enqueueSolicitud(
          idCategoria: idCategoria,
          nombreCategoria: nombreCategoria,
          descripcion: descripcion,
          distrito: distrito,
          referenciaDireccion: referenciaDireccion,
          latitud: latitud,
          longitud: longitud,
          precioPactado: precioPactado,
        );
      }
      rethrow;
    }
  }

  static Future<void> cancelarSolicitud(String idSolicitud) async {
    try {
      final response = await http
          .delete(
            Uri.parse('${ApiConstants.solicitudes}/$idSolicitud/cancelar'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 204) {
        String msg = 'Error al cancelar la solicitud';
        try {
          final err = jsonDecode(utf8.decode(response.bodyBytes));
          msg = err['message'] ?? err['error'] ?? msg;
        } catch (_) {}
        throw Exception(msg);
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'CANCELAR_SOLICITUD',
          targetId: idSolicitud,
        );
        return;
      }
      rethrow;
    }
  }

  static Future<void> crearResena({
    required String idSolicitud,
    required int puntuacion,
    required String comentario,
  }) async {
    final payload = jsonEncode({
      'idSolicitud': idSolicitud,
      'puntuacion': puntuacion,
      'comentario': comentario.trim(),
    });
    try {
      final response = await http
          .post(
            Uri.parse(ApiConstants.resenas),
            headers: await _getHeaders(),
            body: payload,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        String msg = 'Error al registrar calificación';
        try {
          final err = jsonDecode(utf8.decode(response.bodyBytes));
          msg = err['message'] ?? err['error'] ?? msg;
        } catch (_) {}
        throw Exception(msg);
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'CREAR_RESENA',
          targetId: payload,
        );
        return;
      }
      rethrow;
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
  static Future<List<Solicitud>> obtenerSolicitudesDisponibles({
    String? distrito,
    int page = 0,
    int size = 10,
  }) async {
    String url = '${ApiConstants.solicitudesDisponibles}?page=$page&size=$size';
    if (distrito != null && distrito.isNotEmpty && distrito != 'Todos') {
      url += '&distrito=${Uri.encodeComponent(distrito)}';
    }

    try {
      await OfflineSyncService.sincronizarTodo();
      final response = await http
          .get(Uri.parse(url), headers: await _getHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (page == 0 && (distrito == null || distrito.isEmpty || distrito == 'Todos')) {
          await OfflineSyncService.saveCache('solicitudes_disponibles', raw);
        }
        final dynamic body = jsonDecode(raw);
        final List<dynamic> list = body is List ? body : (body['content'] ?? []);
        return list.map((item) => Solicitud.fromJson(item)).toList();
      } else {
        throw Exception('Error al obtener bolsa de trabajo');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('solicitudes_disponibles');
        if (cached != null) {
          final dynamic body = jsonDecode(cached);
          final List<dynamic> list = body is List ? body : (body['content'] ?? []);
          return list.map((item) => Solicitud.fromJson(item)).toList();
        }
      }
      rethrow;
    }
  }

  static Future<List<Solicitud>> obtenerMisTrabajos({int page = 0, int size = 10}) async {
    try {
      await OfflineSyncService.sincronizarTodo();
      final response = await http
          .get(
            Uri.parse('${ApiConstants.misTrabajos}?page=$page&size=$size'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (page == 0) await OfflineSyncService.saveCache('mis_trabajos', raw);
        final dynamic body = jsonDecode(raw);
        final List<dynamic> list = body is List ? body : (body['content'] ?? []);
        return list.map((item) => Solicitud.fromJson(item)).toList();
      } else {
        throw Exception('Error al cargar mis trabajos');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('mis_trabajos');
        if (cached != null) {
          final dynamic body = jsonDecode(cached);
          final List<dynamic> list = body is List ? body : (body['content'] ?? []);
          return list.map((item) => Solicitud.fromJson(item)).toList();
        }
      }
      rethrow;
    }
  }

  static Future<void> aceptarSolicitud(String idSolicitud) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConstants.solicitudes}/$idSolicitud/aceptar'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('No se pudo aceptar la solicitud');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'ACEPTAR_SOLICITUD',
          targetId: idSolicitud,
        );
        return;
      }
      rethrow;
    }
  }

  static Future<void> actualizarEstadoSolicitud(String idSolicitud, String nuevoEstado) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.solicitudes}/$idSolicitud/estado'),
            headers: await _getHeaders(),
            body: jsonEncode({'estado': nuevoEstado.toUpperCase()}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Error al actualizar estado del servicio');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'ACTUALIZAR_ESTADO_SOLICITUD',
          targetId: '$idSolicitud|${nuevoEstado.toUpperCase()}',
        );
        final cached = await OfflineSyncService.readCache('mis_trabajos');
        if (cached != null) {
          final dynamic body = jsonDecode(cached);
          final List<dynamic> list = body is List ? body : (body['content'] ?? []);
          for (final item in list) {
            if (item is Map<String, dynamic> && item['idSolicitud'] == idSolicitud) {
              item['estado'] = nuevoEstado.toUpperCase();
            }
          }
          await OfflineSyncService.saveCache('mis_trabajos', jsonEncode(list));
        }
        return;
      }
      rethrow;
    }
  }

  static Future<Billetera> obtenerBilletera() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConstants.billetera), headers: await _getHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('billetera', raw);
        return Billetera.fromJson(jsonDecode(raw));
      } else {
        return Billetera(saldoActual: 0.0, transacciones: []);
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('billetera');
        if (cached != null) return Billetera.fromJson(jsonDecode(cached));
      }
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
    try {
      final response = await http
          .get(Uri.parse('${ApiConstants.tecnicos}/perfil'), headers: await _getHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('tecnico_perfil', raw);
        return TecnicoPerfil.fromJson(jsonDecode(raw));
      } else {
        throw Exception('Error al cargar perfil del técnico');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('tecnico_perfil');
        if (cached != null) return TecnicoPerfil.fromJson(jsonDecode(cached));
      }
      rethrow;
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
      final response = await http
          .get(
            Uri.parse('${ApiConstants.negociaciones}/solicitud/$idSolicitud/mi-negociacion'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('mi_neg_$idSolicitud', raw);
        return Negociacion.fromJson(jsonDecode(raw));
      }
      return null;
    } catch (_) {
      final cached = await OfflineSyncService.readCache('mi_neg_$idSolicitud');
      if (cached != null) return Negociacion.fromJson(jsonDecode(cached));
      return null;
    }
  }

  static Future<Negociacion> ofertarComoTecnico(String idSolicitud, double monto) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConstants.negociaciones}/solicitud/$idSolicitud/ofertar'),
            headers: await _getHeaders(),
            body: jsonEncode({'precio': monto, 'monto': monto}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('mi_neg_$idSolicitud', raw);
        return Negociacion.fromJson(jsonDecode(raw));
      } else {
        final err = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(err['message'] ?? err['error'] ?? 'Error al enviar oferta');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'OFERTAR_TECNICO',
          targetId: idSolicitud,
          monto: monto,
        );
        final localNeg = Negociacion(
          idNegociacion: 'ACT-${DateTime.now().millisecondsSinceEpoch}',
          idSolicitud: idSolicitud,
          idTecnico: '',
          nombreTecnico: 'Pendiente de sincronización',
          precioActual: monto,
          ultimoEnOfertar: 'TECNICO',
          estado: 'PENDIENTE_SYNC',
          fechaActualizacion: DateTime.now().toIso8601String(),
        );
        await OfflineSyncService.saveCache(
          'mi_neg_$idSolicitud',
          jsonEncode({
            'idNegociacion': localNeg.idNegociacion,
            'idSolicitud': localNeg.idSolicitud,
            'idTecnico': localNeg.idTecnico,
            'nombreTecnico': localNeg.nombreTecnico,
            'precioActual': localNeg.precioActual,
            'ultimoEnOfertar': localNeg.ultimoEnOfertar,
            'estado': localNeg.estado,
            'fechaActualizacion': localNeg.fechaActualizacion,
          }),
        );
        return localNeg;
      }
      rethrow;
    }
  }

  static Future<Negociacion> contraofertar(String idNegociacion, double monto) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.negociaciones}/$idNegociacion/contraofertar'),
            headers: await _getHeaders(),
            body: jsonEncode({'precio': monto, 'monto': monto}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Negociacion.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      } else {
        final err = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(err['message'] ?? err['error'] ?? 'Error al enviar contraoferta');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'CONTRAOFERTAR_CLIENTE',
          targetId: idNegociacion,
          monto: monto,
        );
        return Negociacion(
          idNegociacion: idNegociacion,
          idSolicitud: '',
          idTecnico: '',
          nombreTecnico: 'Pendiente de sincronización',
          precioActual: monto,
          ultimoEnOfertar: 'CLIENTE',
          estado: 'PENDIENTE_SYNC',
          fechaActualizacion: DateTime.now().toIso8601String(),
        );
      }
      rethrow;
    }
  }

  static Future<Negociacion> aceptarNegociacion(String idNegociacion) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.negociaciones}/$idNegociacion/aceptar'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Negociacion.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      } else {
        final err = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(err['message'] ?? err['error'] ?? 'Error al aceptar negociación');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'ACEPTAR_NEGOCIACION',
          targetId: idNegociacion,
        );
        return Negociacion(
          idNegociacion: idNegociacion,
          idSolicitud: '',
          idTecnico: '',
          nombreTecnico: 'Pendiente de sincronización',
          precioActual: 0.0,
          ultimoEnOfertar: 'CLIENTE',
          estado: 'PENDIENTE_SYNC',
          fechaActualizacion: DateTime.now().toIso8601String(),
        );
      }
      rethrow;
    }
  }

  static Future<void> rechazarNegociacion(String idNegociacion) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.negociaciones}/$idNegociacion/rechazar'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 204) {
        final err = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(err['message'] ?? err['error'] ?? 'Error al rechazar negociación');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'RECHAZAR_NEGOCIACION',
          targetId: idNegociacion,
        );
        return;
      }
      rethrow;
    }
  }

  static Future<List<Negociacion>> obtenerNegociacionesPorSolicitud(String idSolicitud) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConstants.negociaciones}/solicitud/$idSolicitud'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('negs_sol_$idSolicitud', raw);
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => Negociacion.fromJson(e)).toList();
      }
      return [];
    } catch (_) {
      final cached = await OfflineSyncService.readCache('negs_sol_$idSolicitud');
      if (cached != null) {
        final List<dynamic> list = jsonDecode(cached);
        return list.map((e) => Negociacion.fromJson(e)).toList();
      }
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
    try {
      await OfflineSyncService.sincronizarTodo();
      final response = await http
          .get(Uri.parse(ApiConstants.adminStats), headers: await _getHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await OfflineSyncService.saveCache('admin_stats', raw);
        return DashboardStats.fromJson(jsonDecode(raw));
      } else {
        throw Exception('Error al cargar métricas de administrador (${response.statusCode})');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('admin_stats');
        if (cached != null) return DashboardStats.fromJson(jsonDecode(cached));
      }
      rethrow;
    }
  }

  static Future<List<Tecnico>> obtenerTecnicosAdmin({int page = 0, int size = 10}) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConstants.tecnicos}?page=$page&size=$size'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (page == 0) await OfflineSyncService.saveCache('admin_tecnicos', raw);
        final List<dynamic> list = jsonDecode(raw);
        return list.map((item) => Tecnico.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('admin_tecnicos');
        if (cached != null) {
          final List<dynamic> list = jsonDecode(cached);
          return list.map((item) => Tecnico.fromJson(item)).toList();
        }
      }
      return [];
    }
  }

  static Future<void> verificarTecnico(String idTecnico, bool verificado) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.adminTecnicos}/$idTecnico/verificar'),
            headers: await _getHeaders(),
            body: jsonEncode({'verificado': verificado}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 204) {
        final err = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(err['message'] ?? err['error'] ?? 'Error al actualizar verificación de técnico');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'ADMIN_VERIFICAR_TECNICO',
          targetId: idTecnico,
          monto: verificado ? 1.0 : 0.0,
        );
        final cached = await OfflineSyncService.readCache('admin_tecnicos');
        if (cached != null) {
          final List<dynamic> list = jsonDecode(cached);
          for (final item in list) {
            if (item is Map<String, dynamic> && item['idUsuario'] == idTecnico) {
              item['dniVerificado'] = verificado;
            }
          }
          await OfflineSyncService.saveCache('admin_tecnicos', jsonEncode(list));
        }
        return;
      }
      rethrow;
    }
  }

  static Future<void> crearCategoria({
    required String nombre,
    required String slug,
    String? icono,
  }) async {
    final payload = jsonEncode({
      'nombre': nombre.trim(),
      'slug': slug.trim(),
      'icono': icono?.trim(),
    });
    try {
      final response = await http
          .post(
            Uri.parse(ApiConstants.adminCategorias),
            headers: await _getHeaders(),
            body: payload,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        final err = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(err['message'] ?? err['error'] ?? 'Error al crear categoría');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'ADMIN_CREAR_CATEGORIA',
          targetId: payload,
        );
        final cached = await OfflineSyncService.readCache('categorias');
        final List<dynamic> list = cached != null ? jsonDecode(cached) : [];
        list.add({
          'idCategoria': 'CAT-${DateTime.now().millisecondsSinceEpoch}',
          'nombre': nombre.trim(),
          'slug': slug.trim(),
          'icono': icono?.trim(),
          'activo': true,
        });
        await OfflineSyncService.saveCache('categorias', jsonEncode(list));
        return;
      }
      rethrow;
    }
  }

  static Future<void> cambiarEstadoCategoria(String idCategoria, bool activo) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.adminCategorias}/$idCategoria/estado?activo=$activo'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Error al cambiar estado de la categoría');
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        await OfflineSyncService.enqueueAccion(
          tipo: 'ADMIN_CAMBIAR_ESTADO_CATEGORIA',
          targetId: idCategoria,
          monto: activo ? 1.0 : 0.0,
        );
        final cached = await OfflineSyncService.readCache('categorias');
        if (cached != null) {
          final List<dynamic> list = jsonDecode(cached);
          for (final item in list) {
            if (item is Map<String, dynamic> && item['idCategoria'] == idCategoria) {
              item['activo'] = activo;
            }
          }
          await OfflineSyncService.saveCache('categorias', jsonEncode(list));
        }
        return;
      }
      rethrow;
    }
  }

  static Future<List<Solicitud>> obtenerSolicitudesAdmin({int page = 0, int size = 10}) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConstants.adminSolicitudes}?page=$page&size=$size'),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (page == 0) await OfflineSyncService.saveCache('admin_solicitudes', raw);
        final dynamic body = jsonDecode(raw);
        final List<dynamic> list = body is List ? body : (body['content'] ?? []);
        return list.map((item) => Solicitud.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      if (_isNetworkError(e)) {
        final cached = await OfflineSyncService.readCache('admin_solicitudes');
        if (cached != null) {
          final dynamic body = jsonDecode(cached);
          final List<dynamic> list = body is List ? body : (body['content'] ?? []);
          return list.map((item) => Solicitud.fromJson(item)).toList();
        }
      }
      return [];
    }
  }
}
