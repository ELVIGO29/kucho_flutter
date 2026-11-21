import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyToken = 'kucho_jwt_token';
  static const String _keyUserId = 'kucho_user_id';
  static const String _keyEmail = 'kucho_user_email';
  static const String _keyNombre = 'kucho_user_nombre';
  static const String _keyRol = 'kucho_user_rol';

  static Future<void> guardarSesion({
    required String token,
    required String id,
    required String email,
    required String nombre,
    required String rol,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyUserId, id);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyNombre, nombre);
    await prefs.setString(_keyRol, rol.toUpperCase());
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<String?> getRol() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRol);
  }

  static Future<String?> getNombre() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNombre);
  }

  static Future<void> guardarNombre(String nombre) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNombre, nombre);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<bool> tieneSesion() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyNombre);
    await prefs.remove(_keyRol);
  }
}
