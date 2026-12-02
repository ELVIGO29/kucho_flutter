import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';

class ClienteHomeViewModel extends ChangeNotifier {
  String _nombreUsuario = 'Cliente';
  List<Categoria> _categorias = [];
  List<Solicitud> _solicitudesActivas = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Perfil
  ClientePerfil? _perfil;
  bool _isLoadingPerfil = false;
  bool _isSavingPerfil = false;
  String? _perfilError;
  String? _perfilSuccess;

  String get nombreUsuario => _nombreUsuario;
  List<Categoria> get categorias => _categorias;
  List<Solicitud> get solicitudesActivas => _solicitudesActivas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ClientePerfil? get perfil => _perfil;
  bool get isLoadingPerfil => _isLoadingPerfil;
  bool get isSavingPerfil => _isSavingPerfil;
  String? get perfilError => _perfilError;
  String? get perfilSuccess => _perfilSuccess;

  Future<void> cargarDatos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nombre = await SessionService.getNombre();
      if (nombre != null && nombre.isNotEmpty) {
        _nombreUsuario = nombre;
      }

      final results = await Future.wait([
        ApiService.listarCategorias(),
        ApiService.obtenerMisSolicitudes(),
      ]);

      final allCategorias = results[0] as List<Categoria>;
      _categorias = allCategorias.where((c) => c.activo).toList();

      final misSols = results[1] as List<Solicitud>;
      _solicitudesActivas = misSols
          .where((s) => s.estado != 'FINALIZADA' && s.estado != 'CANCELADA')
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> cargarPerfil() async {
    _isLoadingPerfil = true;
    _perfilError = null;
    notifyListeners();

    try {
      _perfil = await ApiService.obtenerPerfilCliente();
      _isLoadingPerfil = false;
      notifyListeners();
    } catch (e) {
      _isLoadingPerfil = false;
      _perfilError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> guardarPerfil({
    required String nombre,
    String? correo,
    String? distrito,
    String? tipoDocumento,
    String? numeroDocumento,
  }) async {
    if (nombre.trim().isEmpty) {
      _perfilError = 'El nombre no puede estar vacío';
      notifyListeners();
      return false;
    }

    _isSavingPerfil = true;
    _perfilError = null;
    _perfilSuccess = null;
    notifyListeners();

    try {
      final actualizado = await ApiService.actualizarPerfilCliente(
        nombre: nombre,
        correo: correo,
        distrito: distrito,
        tipoDocumento: tipoDocumento,
        numeroDocumento: numeroDocumento,
      );

      _perfil = actualizado;
      _nombreUsuario = actualizado.nombre;
      await SessionService.guardarNombre(actualizado.nombre);

      _isSavingPerfil = false;
      _perfilSuccess = 'Perfil actualizado correctamente';
      notifyListeners();
      return true;
    } catch (e) {
      _isSavingPerfil = false;
      _perfilError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
