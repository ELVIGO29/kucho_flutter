import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class MisSolicitudesViewModel extends ChangeNotifier {
  static const int pageSize = 10;

  List<Solicitud> _solicitudes = [];
  Map<String, List<Negociacion>> _negociacionesPorSolicitud = {};
  final Map<String, bool> _procesandoNegociacion = {};
  bool _isLoading = true;
  int _currentPage = 0;
  bool _hasNextPage = false;
  String? _errorMessage;
  String? _successMessage;

  List<Solicitud> get solicitudes => _solicitudes;
  Map<String, List<Negociacion>> get negociacionesPorSolicitud => _negociacionesPorSolicitud;
  Map<String, bool> get procesandoNegociacion => _procesandoNegociacion;
  bool get isLoading => _isLoading;
  int get currentPage => _currentPage;
  bool get hasNextPage => _hasNextPage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> cargarSolicitudes({int? page}) async {
    if (page != null) _currentPage = page;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await ApiService.obtenerMisSolicitudes(page: _currentPage, size: pageSize);
      _hasNextPage = list.length >= pageSize;
      final Map<String, List<Negociacion>> negsMap = {};

      final solicitudesAbiertas = list.where(
        (s) => s.estado.toUpperCase() == 'ABIERTO' || s.estado.toUpperCase() == 'PENDIENTE',
      );

      await Future.wait(
        solicitudesAbiertas.map((sol) async {
          try {
            final negs = await ApiService.obtenerNegociacionesPorSolicitud(sol.idSolicitud);
            negsMap[sol.idSolicitud] = negs;
          } catch (_) {
            negsMap[sol.idSolicitud] = [];
          }
        }),
      );

      _solicitudes = list;
      _negociacionesPorSolicitud = negsMap;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> paginaAnterior() async {
    if (_currentPage > 0) {
      await cargarSolicitudes(page: _currentPage - 1);
    }
  }

  Future<void> paginaSiguiente() async {
    if (_hasNextPage) {
      await cargarSolicitudes(page: _currentPage + 1);
    }
  }

  Future<bool> aceptarOferta(Negociacion neg) async {
    _procesandoNegociacion[neg.idNegociacion] = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.aceptarNegociacion(neg.idNegociacion);
      _procesandoNegociacion[neg.idNegociacion] = false;
      _successMessage = '¡Oferta de S/ ${neg.precioActual.toStringAsFixed(2)} aceptada!';
      await cargarSolicitudes();
      return true;
    } catch (e) {
      _procesandoNegociacion[neg.idNegociacion] = false;
      _errorMessage = 'No se pudo aceptar la oferta: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> contraofertar(Negociacion neg, double nuevoPrecio) async {
    _procesandoNegociacion[neg.idNegociacion] = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.contraofertar(neg.idNegociacion, nuevoPrecio);
      _procesandoNegociacion[neg.idNegociacion] = false;
      _successMessage = '¡Contraoferta de S/ ${nuevoPrecio.toStringAsFixed(2)} enviada!';
      await cargarSolicitudes();
      return true;
    } catch (e) {
      _procesandoNegociacion[neg.idNegociacion] = false;
      _errorMessage = 'Error al contraofertar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> rechazarOferta(Negociacion neg) async {
    _procesandoNegociacion[neg.idNegociacion] = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.rechazarNegociacion(neg.idNegociacion);
      _procesandoNegociacion[neg.idNegociacion] = false;
      _successMessage = 'Oferta rechazada';
      await cargarSolicitudes();
      return true;
    } catch (e) {
      _procesandoNegociacion[neg.idNegociacion] = false;
      _errorMessage = 'Error al rechazar oferta: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelarSolicitud(String idSolicitud) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.cancelarSolicitud(idSolicitud);
      _successMessage = 'Solicitud cancelada';
      await cargarSolicitudes();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cancelar la solicitud: $e';
      notifyListeners();
      return false;
    }
  }
}
