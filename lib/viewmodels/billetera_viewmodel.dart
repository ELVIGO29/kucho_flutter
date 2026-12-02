import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class BilleteraViewModel extends ChangeNotifier {
  static const int pageSize = 8;

  Billetera? _billetera;
  bool _isLoading = true;
  bool _isRecargando = false;
  int _currentPage = 0;
  String? _errorMessage;
  String? _successMessage;

  Billetera? get billetera => _billetera;
  bool get isLoading => _isLoading;
  bool get isRecargando => _isRecargando;
  int get currentPage => _currentPage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  int get totalPages {
    final total = _billetera?.transacciones.length ?? 0;
    if (total == 0) return 1;
    return (total / pageSize).ceil();
  }

  bool get hasNextPage => _currentPage + 1 < totalPages;

  List<TransaccionBilletera> get transaccionesPaginadas {
    final list = _billetera?.transacciones ?? [];
    if (list.isEmpty) return [];
    final start = _currentPage * pageSize;
    if (start >= list.length) return [];
    final end = (start + pageSize).clamp(0, list.length);
    return list.sublist(start, end);
  }

  void paginaAnterior() {
    if (_currentPage > 0) {
      _currentPage--;
      notifyListeners();
    }
  }

  void paginaSiguiente() {
    if (hasNextPage) {
      _currentPage++;
      notifyListeners();
    }
  }

  Future<void> cargarBilletera() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _billetera = await ApiService.obtenerBilletera();
      _currentPage = 0;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> recargarSaldo(double monto) async {
    if (monto <= 0) {
      _errorMessage = 'El monto debe ser mayor a 0';
      notifyListeners();
      return false;
    }

    _isRecargando = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updated = await ApiService.recargarBilletera(monto);
      _billetera = updated;
      _isRecargando = false;
      _successMessage = 'Recarga de S/ ${monto.toStringAsFixed(2)} exitosa';
      notifyListeners();
      return true;
    } catch (e) {
      _isRecargando = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
