import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/offline_sync_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';

class AdminDashboardViewModel extends ChangeNotifier {
  static const int pageSize = 10;
  static const int categoriasPageSize = 8;

  DashboardStats? _stats;
  List<Tecnico> _tecnicos = [];
  List<Categoria> _categorias = [];
  List<Solicitud> _solicitudes = [];
  bool _isLoading = true;
  String? _errorMessage;

  int _tecnicosPage = 0;
  bool _tecnicosHasNext = false;
  int _solicitudesPage = 0;
  bool _solicitudesHasNext = false;
  int _categoriasPage = 0;

  DashboardStats? get stats => _stats;
  List<Tecnico> get tecnicos => _tecnicos;
  List<Categoria> get categorias => _categorias;
  List<Solicitud> get solicitudes => _solicitudes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get tecnicosPage => _tecnicosPage;
  bool get tecnicosHasNext => _tecnicosHasNext;
  int get solicitudesPage => _solicitudesPage;
  bool get solicitudesHasNext => _solicitudesHasNext;
  int get categoriasPage => _categoriasPage;
  int get categoriasTotalPages =>
      _categorias.isEmpty ? 1 : (_categorias.length / categoriasPageSize).ceil();
  bool get categoriasHasNext => _categoriasPage + 1 < categoriasTotalPages;

  List<Categoria> get categoriasPaginadas {
    if (_categorias.isEmpty) return [];
    final start = _categoriasPage * categoriasPageSize;
    if (start >= _categorias.length) return [];
    final end = (start + categoriasPageSize).clamp(0, _categorias.length);
    return _categorias.sublist(start, end);
  }

  Future<void> cargarTodo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await OfflineSyncService.sincronizarTodo();
      final statsFuture = ApiService.obtenerAdminStats().catchError((_) {
        return DashboardStats(
          totalTecnicosActivos: 0,
          totalClientesRegistrados: 0,
          solicitudesActivas: 0,
          solicitudesFinalizadas: 0,
          calificacionPromedio: 0.0,
          totalRecaudado: 0.0,
        );
      });

      final tecnicosFuture = ApiService.obtenerTecnicosAdmin(page: _tecnicosPage, size: pageSize).catchError((_) => <Tecnico>[]);
      final categoriasFuture = ApiService.listarCategorias().catchError((_) => <Categoria>[]);
      final solicitudesFuture = ApiService.obtenerSolicitudesAdmin(page: _solicitudesPage, size: pageSize).catchError((_) => <Solicitud>[]);

      final results = await Future.wait([
        statsFuture,
        tecnicosFuture,
        categoriasFuture,
        solicitudesFuture,
      ]);

      _stats = results[0] as DashboardStats;
      _tecnicos = results[1] as List<Tecnico>;
      _tecnicosHasNext = _tecnicos.length >= pageSize;
      _categorias = results[2] as List<Categoria>;
      _solicitudes = results[3] as List<Solicitud>;
      _solicitudesHasNext = _solicitudes.length >= pageSize;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> tecnicosAnterior() async {
    if (_tecnicosPage > 0) {
      _tecnicosPage--;
      await cargarTodo();
    }
  }

  Future<void> tecnicosSiguiente() async {
    if (_tecnicosHasNext) {
      _tecnicosPage++;
      await cargarTodo();
    }
  }

  Future<void> solicitudesAnterior() async {
    if (_solicitudesPage > 0) {
      _solicitudesPage--;
      await cargarTodo();
    }
  }

  Future<void> solicitudesSiguiente() async {
    if (_solicitudesHasNext) {
      _solicitudesPage++;
      await cargarTodo();
    }
  }

  void categoriasAnterior() {
    if (_categoriasPage > 0) {
      _categoriasPage--;
      notifyListeners();
    }
  }

  void categoriasSiguiente() {
    if (categoriasHasNext) {
      _categoriasPage++;
      notifyListeners();
    }
  }

  Future<bool> toggleVerificado(Tecnico tec) async {
    _errorMessage = null;
    try {
      await ApiService.verificarTecnico(tec.idUsuario, !tec.dniVerificado);
      await cargarTodo();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleCategoria(Categoria cat) async {
    _errorMessage = null;
    try {
      await ApiService.cambiarEstadoCategoria(cat.idCategoria, !cat.activo);
      await cargarTodo();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> crearCategoria({
    required String nombre,
    required String slug,
    String? icono,
  }) async {
    _errorMessage = null;
    try {
      await ApiService.crearCategoria(
        nombre: nombre.trim(),
        slug: slug.trim(),
        icono: icono != null && icono.trim().isNotEmpty ? icono.trim() : null,
      );
      await cargarTodo();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> cerrarSesion() async {
    await SessionService.cerrarSesion();
  }
}
