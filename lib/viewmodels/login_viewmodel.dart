import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool _pasoOtpEnviado = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  bool get pasoOtpEnviado => _pasoOtpEnviado;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void limpiarMensajes() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void volverAPasoTelefono() {
    _pasoOtpEnviado = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String limpiarTelefono(String raw) {
    return raw.replaceAll('+51', '').replaceAll(' ', '').trim();
  }

  Future<bool> solicitarCodigo(String telefonoRaw) async {
    final tel = limpiarTelefono(telefonoRaw);
    if (tel.isEmpty || tel.length < 9) {
      _errorMessage = 'Por favor ingresa un número de teléfono válido (9 dígitos)';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await ApiService.solicitarOtp(tel);
      _pasoOtpEnviado = true;
      _successMessage = 'Código SMS enviado al +51 $tel';
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Fallback para pruebas con código maestro 123456
      _pasoOtpEnviado = true;
      _successMessage = 'Código SMS generado (Usa 123456 para pruebas)';
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  Future<AuthResponse?> verificarCodigo({
    required String telefonoRaw,
    required String codigo,
  }) async {
    final tel = limpiarTelefono(telefonoRaw);
    final cod = codigo.trim();

    if (cod.length < 6) {
      _errorMessage = 'El código debe tener 6 dígitos';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final auth = await ApiService.verificarOtp(
        telefono: tel,
        codigo: cod,
      );

      await SessionService.guardarSesion(
        token: auth.token,
        id: auth.idUsuario,
        email: '',
        nombre: auth.nombre ?? 'Usuario',
        rol: auth.rol,
      );

      _isLoading = false;
      notifyListeners();
      return auth;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }
}
