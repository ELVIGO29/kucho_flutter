import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';

class TecnicoPerfilViewModel extends ChangeNotifier {
  TecnicoPerfil? _perfil;
  bool _isLoading = true;
  bool _isSavingPerfil = false;
  bool _isSavingDoc = false;
  String? _errorMessage;

  TecnicoPerfil? get perfil => _perfil;
  bool get isLoading => _isLoading;
  bool get isSavingPerfil => _isSavingPerfil;
  bool get isSavingDoc => _isSavingDoc;
  String? get errorMessage => _errorMessage;

  Future<void> cargarPerfil() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _perfil = await ApiService.obtenerPerfilTecnico();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> guardarInfoProfesional({
    required String biografia,
    required String zonasRaw,
  }) async {
    _isSavingPerfil = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final zonasList = zonasRaw
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      _perfil = await ApiService.actualizarPerfilTecnico(
        biografia: biografia.trim(),
        zonas: zonasList,
      );
      _isSavingPerfil = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSavingPerfil = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> guardarDocumento({
    required String tipoDocumento,
    required String numeroDocumento,
  }) async {
    if (numeroDocumento.trim().isEmpty) {
      _errorMessage = 'Ingresa el número de documento';
      notifyListeners();
      return false;
    }

    _isSavingDoc = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _perfil = await ApiService.registrarDocumentoTecnico(
        tipoDocumento: tipoDocumento,
        numeroDocumento: numeroDocumento.trim(),
      );
      _isSavingDoc = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSavingDoc = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> cerrarSesion() async {
    await SessionService.cerrarSesion();
  }
}
