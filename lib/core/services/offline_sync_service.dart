import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../../models/models.dart';
import 'session_service.dart';

/// Servicio Offline-First (Cache + Outbox Pattern) para Kucho Flutter.
/// Mantiene paridad funcional con el Outbox SQLite de Kucho Kotlin.
class OfflineSyncService {
  static const String _pendingSolicitudesKey = 'offline_pending_solicitudes';
  static const String _pendingAccionesKey = 'offline_pending_acciones';
  static const String _cachePrefix = 'offline_cache_';
  static bool _isSyncing = false;

  static Future<void> saveCache(String key, String rawJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_cachePrefix$key', rawJson);
  }

  static Future<String?> readCache(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_cachePrefix$key');
  }

  static Future<Solicitud> enqueueSolicitud({
    required String idCategoria,
    required String nombreCategoria,
    required String descripcion,
    required String distrito,
    String? referenciaDireccion,
    double? latitud,
    double? longitud,
    double? precioPactado,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingSolicitudesKey);
    final List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    final idLocal = 'LOCAL-${DateTime.now().millisecondsSinceEpoch}';
    final fecha = DateTime.now().toIso8601String();

    final entry = <String, dynamic>{
      'idLocal': idLocal,
      'idCategoria': idCategoria,
      'nombreCategoria': nombreCategoria,
      'descripcion': descripcion.trim(),
      'distrito': distrito.trim(),
      'referenciaDireccion': referenciaDireccion?.trim(),
      'latitud': latitud,
      'longitud': longitud,
      'precioPactado': precioPactado,
      'fechaCreacion': fecha,
    };

    list.add(entry);
    await prefs.setString(_pendingSolicitudesKey, jsonEncode(list));

    return Solicitud(
      idSolicitud: idLocal,
      descripcion: descripcion.trim(),
      distrito: distrito.trim(),
      referenciaDireccion: referenciaDireccion?.trim(),
      latitud: latitud,
      longitud: longitud,
      estado: 'PENDIENTE_SYNC',
      precioPactado: precioPactado,
      fechaCreacion: fecha,
      idCliente: '',
      nombreCliente: 'Tú (Guardado Offline)',
      nombreCategoria: nombreCategoria,
    );
  }

  static Future<List<Solicitud>> getPendingSolicitudes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingSolicitudesKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> list = jsonDecode(raw);
    return list
        .map(
          (item) => Solicitud(
            idSolicitud: item['idLocal'] ?? '',
            descripcion: item['descripcion'] ?? '',
            distrito: item['distrito'] ?? 'Trujillo',
            referenciaDireccion: item['referenciaDireccion'],
            latitud: item['latitud'] != null ? (item['latitud'] as num).toDouble() : null,
            longitud: item['longitud'] != null ? (item['longitud'] as num).toDouble() : null,
            estado: 'PENDIENTE_SYNC',
            precioPactado: item['precioPactado'] != null
                ? (item['precioPactado'] as num).toDouble()
                : null,
            fechaCreacion: item['fechaCreacion'] ?? '',
            idCliente: '',
            nombreCliente: 'Tú (Guardado Offline)',
            nombreCategoria: item['nombreCategoria'] ?? 'Servicio General',
          ),
        )
        .toList();
  }

  static Future<void> enqueueAccion({
    required String tipo,
    required String targetId,
    double? monto,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingAccionesKey);
    final List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    list.add({
      'idLocal': 'ACT-${DateTime.now().millisecondsSinceEpoch}',
      'tipo': tipo,
      'targetId': targetId,
      'monto': monto,
      'fechaCreacion': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_pendingAccionesKey, jsonEncode(list));
  }

  static Future<int> sincronizarTodo() async {
    if (_isSyncing) return 0;
    final token = await SessionService.getToken();
    if (token == null || token.isEmpty) return 0;

    _isSyncing = true;
    int sincronizadas = 0;

    try {
      final prefs = await SharedPreferences.getInstance();
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // 1. Sincronizar solicitudes pendientes
      final rawSol = prefs.getString(_pendingSolicitudesKey);
      if (rawSol != null && rawSol.isNotEmpty) {
        final List<dynamic> solList = jsonDecode(rawSol);
        final List<dynamic> restantesSol = [];

        for (final item in solList) {
          try {
            final res = await http
                .post(
                  Uri.parse(ApiConstants.solicitudes),
                  headers: headers,
                  body: jsonEncode({
                    'idCategoria': item['idCategoria'],
                    'descripcion': item['descripcion'],
                    'distrito': item['distrito'],
                    'referenciaDireccion': item['referenciaDireccion'],
                    'latitud': item['latitud'],
                    'longitud': item['longitud'],
                    'precioPactado': item['precioPactado'],
                  }),
                )
                .timeout(const Duration(seconds: 10));

            if (res.statusCode == 200 || res.statusCode == 201) {
              sincronizadas++;
            } else if (res.statusCode == 401 || res.statusCode == 403) {
              restantesSol.add(item);
              break;
            } else {
              restantesSol.add(item);
            }
          } catch (_) {
            restantesSol.add(item);
          }
        }
        await prefs.setString(_pendingSolicitudesKey, jsonEncode(restantesSol));
      }

      // 2. Sincronizar acciones de técnico/cliente pendientes
      final rawAct = prefs.getString(_pendingAccionesKey);
      if (rawAct != null && rawAct.isNotEmpty) {
        final List<dynamic> actList = jsonDecode(rawAct);
        final List<dynamic> restantesAct = [];

        for (final item in actList) {
          try {
            final tipo = item['tipo'] as String? ?? '';
            final targetId = item['targetId'] as String? ?? '';
            final monto = item['monto'] != null ? (item['monto'] as num).toDouble() : 0.0;

            late http.Response res;
            switch (tipo) {
              case 'OFERTAR_TECNICO':
                res = await http
                    .post(
                      Uri.parse('${ApiConstants.negociaciones}/solicitud/$targetId/ofertar'),
                      headers: headers,
                      body: jsonEncode({'precio': monto, 'monto': monto}),
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'CONTRAOFERTAR_CLIENTE':
                res = await http
                    .put(
                      Uri.parse('${ApiConstants.negociaciones}/$targetId/contraofertar'),
                      headers: headers,
                      body: jsonEncode({'precio': monto, 'monto': monto}),
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'ACEPTAR_NEGOCIACION':
                res = await http
                    .put(
                      Uri.parse('${ApiConstants.negociaciones}/$targetId/aceptar'),
                      headers: headers,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'RECHAZAR_NEGOCIACION':
                res = await http
                    .put(
                      Uri.parse('${ApiConstants.negociaciones}/$targetId/rechazar'),
                      headers: headers,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'ACEPTAR_SOLICITUD':
                res = await http
                    .post(
                      Uri.parse('${ApiConstants.solicitudes}/$targetId/aceptar'),
                      headers: headers,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'CANCELAR_SOLICITUD':
                res = await http
                    .delete(
                      Uri.parse('${ApiConstants.solicitudes}/$targetId/cancelar'),
                      headers: headers,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'ACTUALIZAR_ESTADO_SOLICITUD':
                final parts = targetId.split('|');
                if (parts.length == 2) {
                  res = await http
                      .put(
                        Uri.parse('${ApiConstants.solicitudes}/${parts[0]}/estado'),
                        headers: headers,
                        body: jsonEncode({'estado': parts[1].toUpperCase()}),
                      )
                      .timeout(const Duration(seconds: 10));
                } else {
                  continue;
                }
                break;
              case 'CREAR_RESENA':
                res = await http
                    .post(
                      Uri.parse(ApiConstants.resenas),
                      headers: headers,
                      body: targetId,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'ADMIN_VERIFICAR_TECNICO':
                res = await http
                    .put(
                      Uri.parse('${ApiConstants.adminTecnicos}/$targetId/verificar'),
                      headers: headers,
                      body: jsonEncode({'verificado': monto >= 0.5}),
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'ADMIN_CREAR_CATEGORIA':
                res = await http
                    .post(
                      Uri.parse(ApiConstants.adminCategorias),
                      headers: headers,
                      body: targetId,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              case 'ADMIN_CAMBIAR_ESTADO_CATEGORIA':
                final activo = monto >= 0.5;
                res = await http
                    .put(
                      Uri.parse('${ApiConstants.adminCategorias}/$targetId/estado?activo=$activo'),
                      headers: headers,
                    )
                    .timeout(const Duration(seconds: 10));
                break;
              default:
                continue;
            }

            if (res.statusCode == 401 || res.statusCode == 403) {
              restantesAct.add(item);
              break;
            } else if ((res.statusCode >= 200 && res.statusCode < 300) ||
                res.statusCode == 409) {
              sincronizadas++;
            } else {
              restantesAct.add(item);
            }
          } catch (_) {
            restantesAct.add(item);
          }
        }
        await prefs.setString(_pendingAccionesKey, jsonEncode(restantesAct));
      }
    } finally {
      _isSyncing = false;
    }

    return sincronizadas;
  }
}
