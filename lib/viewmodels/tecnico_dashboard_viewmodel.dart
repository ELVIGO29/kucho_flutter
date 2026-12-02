import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';

class TecnicoDashboardViewModel extends ChangeNotifier {
  String _nombreTecnico = 'Técnico';
  TecnicoPerfil? _perfil;

  String get nombreTecnico => _nombreTecnico;
  TecnicoPerfil? get perfil => _perfil;

  Future<void> cargarInfo() async {
    final nombre = await SessionService.getNombre();
    if (nombre != null && nombre.isNotEmpty) {
      _nombreTecnico = nombre;
      notifyListeners();
    }

    try {
      final p = await ApiService.obtenerPerfilTecnico();
      _perfil = p;
      _nombreTecnico = p.nombre;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> cerrarSesion() async {
    await SessionService.cerrarSesion();
  }
}
