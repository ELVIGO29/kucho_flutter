import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class BolsaTrabajosViewModel extends ChangeNotifier {
  static const int pageSize = 10;

  List<Solicitud> _todas = [];
  List<Solicitud> _filtradas = [];
  Billetera? _billetera;
  TecnicoPerfil? _perfil;
  bool _isLoading = true;
  bool _isProcessing = false;
  int _currentPage = 0;
  bool _hasNextPage = false;
  String _filtroDistrito = '';
  final Map<String, Negociacion?> _negociaciones = {};
  String? _errorMessage;
  String? _successMessage;

  List<Solicitud> get todas => _todas;
  List<Solicitud> get filtradas => _filtradas;
  Billetera? get billetera => _billetera;
  TecnicoPerfil? get perfil => _perfil;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  int get currentPage => _currentPage;
  bool get hasNextPage => _hasNextPage;
  String get filtroDistrito => _filtroDistrito;
  Map<String, Negociacion?> get negociaciones => _negociaciones;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void setFiltroDistrito(String distrito) {
    _filtroDistrito = distrito;
    _aplicarFiltro();
    notifyListeners();
  }

  void _aplicarFiltro() {
    if (_filtroDistrito.trim().isEmpty) {
      _filtradas = List.from(_todas);
    } else {
      final query = _filtroDistrito.trim().toLowerCase();
      _filtradas = _todas.where((s) => s.distrito.toLowerCase().contains(query)).toList();
    }
  }

  Future<void> cargarTodo({int? page}) async {
    if (page != null) _currentPage = page;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiService.obtenerPerfilTecnico(),
        ApiService.obtenerBilletera(),
        ApiService.obtenerSolicitudesDisponibles(page: _currentPage, size: pageSize),
      ]);

      _perfil = results[0] as TecnicoPerfil;
      _billetera = results[1] as Billetera;
      _todas = results[2] as List<Solicitud>;
      _hasNextPage = _todas.length >= pageSize;

      _aplicarFiltro();

      _isLoading = false;
      notifyListeners();

      // Cargar negociaciones asociadas
      for (var sol in _todas) {
        ApiService.obtenerMiNegociacion(sol.idSolicitud).then((neg) {
          _negociaciones[sol.idSolicitud] = neg;
          notifyListeners();
        }).catchError((_) {});
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> paginaAnterior() async {
    if (_currentPage > 0) {
      await cargarTodo(page: _currentPage - 1);
    }
  }

  Future<void> paginaSiguiente() async {
    if (_hasNextPage) {
      await cargarTodo(page: _currentPage + 1);
    }
  }

  Future<bool> postularAOfertar(String idSolicitud, double precio) async {
    if (precio <= 0) {
      _errorMessage = 'Ingresa un monto válido';
      notifyListeners();
      return false;
    }

    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final neg = await ApiService.ofertarComoTecnico(idSolicitud, precio);
      _negociaciones[idSolicitud] = neg;
      _isProcessing = false;
      _successMessage = '¡Oferta de S/ ${precio.toStringAsFixed(2)} enviada al cliente!';
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> rechazarNegociacion(String idNegociacion) async {
    try {
      await ApiService.rechazarNegociacion(idNegociacion);
      await cargarTodo();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> aceptarDirecto(String idSolicitud) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.aceptarSolicitud(idSolicitud);
      _isProcessing = false;
      _successMessage = '¡Trabajo aceptado exitosamente!';
      await cargarTodo();
      return true;
    } catch (e) {
      _isProcessing = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
