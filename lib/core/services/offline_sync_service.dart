import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import '../constants/api_constants.dart';
import '../../models/models.dart';
import 'local_db_helper.dart';
import 'session_service.dart';

/// Servicio Offline-First (SQLite Cache + Outbox Pattern) para Kucho Flutter.
/// Mantiene paridad funcional y de almacenamiento con el Outbox SQLite de Kucho Kotlin.
class OfflineSyncService {
  static bool _isSyncing = false;

  static Future<void> saveCache(String key, String rawJson) async {
    final db = await LocalDbHelper.database;
    await db.insert(
      'kv_cache',
      {'cacheKey': key, 'jsonValue': rawJson},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<String?> readCache(String key) async {
    final db = await LocalDbHelper.database;
    final rows = await db.query(
      'kv_cache',
      columns: ['jsonValue'],
      where: 'cacheKey = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['jsonValue'] as String?;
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
    final db = await LocalDbHelper.database;
    final idLocal = 'LOCAL-${DateTime.now().millisecondsSinceEpoch}';
    final fecha = DateTime.now().toIso8601String();

    await db.insert(
      'solicitudes_pendientes_sync',
      {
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
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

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
    final db = await LocalDbHelper.database;
    final rows = await db.query(
      'solicitudes_pendientes_sync',
      orderBy: 'fechaCreacion DESC',
    );
    return rows
        .map(
          (item) => Solicitud(
            idSolicitud: (item['idLocal'] as String?) ?? '',
            descripcion: (item['descripcion'] as String?) ?? '',
            distrito: (item['distrito'] as String?) ?? 'Trujillo',
            referenciaDireccion: item['referenciaDireccion'] as String?,
            latitud: item['latitud'] != null ? (item['latitud'] as num).toDouble() : null,
            longitud: item['longitud'] != null ? (item['longitud'] as num).toDouble() : null,
            estado: 'PENDIENTE_SYNC',
            precioPactado: item['precioPactado'] != null
                ? (item['precioPactado'] as num).toDouble()
                : null,
            fechaCreacion: (item['fechaCreacion'] as String?) ?? '',
            idCliente: '',
            nombreCliente: 'Tú (Guardado Offline)',
            nombreCategoria: (item['nombreCategoria'] as String?) ?? 'Servicio General',
          ),
        )
        .toList();
  }

  static Future<void> enqueueAccion({
    required String tipo,
    required String targetId,
    double? monto,
  }) async {
    final db = await LocalDbHelper.database;
    await db.insert(
      'acciones_pendientes_sync',
      {
        'idLocal': 'ACT-${DateTime.now().microsecondsSinceEpoch}',
        'tipo': tipo,
        'targetId': targetId,
        'monto': monto,
        'fechaCreacion': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getPendingAcciones() async {
    final db = await LocalDbHelper.database;
    return db.query('acciones_pendientes_sync', orderBy: 'fechaCreacion ASC');
  }

  static Future<int> sincronizarTodo() async {
    if (_isSyncing) return 0;
    final token = await SessionService.getToken();
    if (token == null || token.isEmpty) return 0;

    _isSyncing = true;
    int sincronizadas = 0;

    try {
      final db = await LocalDbHelper.database;
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // 1. Sincronizar solicitudes pendientes desde SQLite
      final solRows = await db.query('solicitudes_pendientes_sync', orderBy: 'fechaCreacion ASC');
      for (final item in solRows) {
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
            await db.delete(
              'solicitudes_pendientes_sync',
              where: 'idLocal = ?',
              whereArgs: [item['idLocal']],
            );
            sincronizadas++;
          } else if (res.statusCode == 401 || res.statusCode == 403) {
            break;
          }
        } catch (_) {
          // Mantener en SQLite para el próximo reintento
        }
      }

      // 2. Sincronizar acciones de cliente, técnico y admin desde SQLite
      final actRows = await db.query('acciones_pendientes_sync', orderBy: 'fechaCreacion ASC');
      for (final item in actRows) {
        try {
          final tipo = (item['tipo'] as String?) ?? '';
          final targetId = (item['targetId'] as String?) ?? '';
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
            break;
          } else if ((res.statusCode >= 200 && res.statusCode < 300) ||
              res.statusCode == 409) {
            await db.delete(
              'acciones_pendientes_sync',
              where: 'idLocal = ?',
              whereArgs: [item['idLocal']],
            );
            sincronizadas++;
          }
        } catch (_) {
          // Mantener en SQLite para el próximo reintento
        }
      }
    } finally {
      _isSyncing = false;
    }

    return sincronizadas;
  }
}
