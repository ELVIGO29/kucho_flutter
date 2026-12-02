import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';

class CrearResenaViewModel extends ChangeNotifier {
  int _estrellas = 5;
  bool _enviando = false;
  String? _errorMessage;

  int get estrellas => _estrellas;
  bool get enviando => _enviando;
  String? get errorMessage => _errorMessage;

  void setEstrellas(int valor) {
    _estrellas = valor;
    notifyListeners();
  }

  Future<bool> enviarResena({
    required String idSolicitud,
    required String comentario,
  }) async {
    final com = comentario.trim();
    if (com.isEmpty) {
      _errorMessage = 'Por favor escribe tu opinión del servicio';
      notifyListeners();
      return false;
    }

    _enviando = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.crearResena(
        idSolicitud: idSolicitud,
        puntuacion: _estrellas,
        comentario: com,
      );
      _enviando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _enviando = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
