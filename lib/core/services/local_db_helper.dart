import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Helper SQLite local para Kucho Flutter (`kucho_local.db`).
/// Mantiene paridad de esquema con KuchoDbHelper.kt (Outbox + Caché).
class LocalDbHelper {
  static const String _dbName = 'kucho_local.db';
  static const int _dbVersion = 1;
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    _db = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS solicitudes_pendientes_sync (
            idLocal TEXT PRIMARY KEY,
            idCategoria TEXT NOT NULL,
            nombreCategoria TEXT,
            descripcion TEXT NOT NULL,
            distrito TEXT NOT NULL,
            referenciaDireccion TEXT,
            latitud REAL,
            longitud REAL,
            precioPactado REAL,
            fechaCreacion TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS acciones_pendientes_sync (
            idLocal TEXT PRIMARY KEY,
            tipo TEXT NOT NULL,
            targetId TEXT NOT NULL,
            monto REAL,
            fechaCreacion TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS kv_cache (
            cacheKey TEXT PRIMARY KEY,
            jsonValue TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  /// Limpia todas las tablas locales (útil en pruebas unitarias).
  static Future<void> clearAllForTest() async {
    final db = await database;
    await db.delete('solicitudes_pendientes_sync');
    await db.delete('acciones_pendientes_sync');
    await db.delete('kv_cache');
  }
}
