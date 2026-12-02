import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class MisTrabajosViewModel extends ChangeNotifier {
  List<Solicitud> _trabajos = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Solicitud> get trabajos => _trabajos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> cargarTrabajos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _trabajos = await ApiService.obtenerMisTrabajos();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> actualizarEstado(String id, String estado) async {
    _errorMessage = null;
    try {
      await ApiService.actualizarEstadoSolicitud(id, estado);
      await cargarTrabajos();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
