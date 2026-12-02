import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';

class RegistroViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<AuthResponse?> registrar({
    required String nombre,
    required String telefono,
    required String contrasena,
    required String rol,
    required String tipoDocumento,
    String? correo,
    String? distrito,
    String? numeroDocumento,
    String? biografia,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.registro(
        nombre: nombre.trim(),
        telefono: telefono.trim(),
        contrasena: contrasena.trim(),
        rol: rol,
        tipoDocumento: tipoDocumento,
        correo: correo != null && correo.trim().isNotEmpty ? correo.trim() : null,
        distrito: distrito != null && distrito.trim().isNotEmpty ? distrito.trim() : null,
        numeroDocumento: numeroDocumento != null && numeroDocumento.trim().isNotEmpty
            ? numeroDocumento.trim()
            : null,
        biografia: rol == 'TECNICO' && biografia != null && biografia.trim().isNotEmpty
            ? biografia.trim()
            : null,
      );

      final emailSesion = (correo == null || correo.trim().isEmpty)
          ? '${telefono.trim()}@kucho.pe'
          : correo.trim();

      await SessionService.guardarSesion(
        token: res.token,
        id: res.idUsuario,
        email: emailSesion,
        nombre: res.nombre ?? nombre.trim(),
        rol: res.rol,
      );

      _isLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }
}
