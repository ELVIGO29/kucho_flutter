import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/location_service.dart';
import '../../models/models.dart';

class CrearSolicitudViewModel extends ChangeNotifier {
  List<Categoria> _categorias = [];
  String? _categoriaSeleccionadaId;
  String _distrito = 'Trujillo';
  bool _cargando = false;
  bool _enviando = false;
  bool _buscandoUbicacion = false;
  double? _latitud;
  double? _longitud;
  String? _direccionDetectada;
  String? _errorMessage;
  String? _successMessage;

  List<Categoria> get categorias => _categorias;
  String? get categoriaSeleccionadaId => _categoriaSeleccionadaId;
  String get distrito => _distrito;
  bool get cargando => _cargando;
  bool get enviando => _enviando;
  bool get buscandoUbicacion => _buscandoUbicacion;
  double? get latitud => _latitud;
  double? get longitud => _longitud;
  String? get direccionDetectada => _direccionDetectada;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  final List<String> distritos = const [
    'Trujillo',
    'Víctor Larco Herrera',
    'Huanchaco',
    'La Esperanza',
    'El Porvenir',
    'Florencia de Mora',
    'Moche',
    'Salaverry',
    'Laredo',
  ];

  void setCategoria(String id) {
    _categoriaSeleccionadaId = id;
    notifyListeners();
  }

  void setDistrito(String dist) {
    _distrito = dist;
    notifyListeners();
  }

  Future<String?> capturarUbicacionActual() async {
    _buscandoUbicacion = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loc = await LocationService.obtenerUbicacionActual();
      _latitud = loc.latitud;
      _longitud = loc.longitud;
      _direccionDetectada = loc.direccion;
      _buscandoUbicacion = false;
      notifyListeners();
      return loc.direccion;
    } catch (e) {
      _buscandoUbicacion = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<void> cargarCategorias({Categoria? categoriaPrevia}) async {
    _cargando = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await ApiService.listarCategorias();
      _categorias = list.where((c) => c.activo).toList();
      if (categoriaPrevia != null) {
        _categoriaSeleccionadaId = categoriaPrevia.idCategoria;
      } else if (_categoriaSeleccionadaId == null && _categorias.isNotEmpty) {
        _categoriaSeleccionadaId = _categorias.first.idCategoria;
      }
      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _errorMessage = 'Error al cargar categorías: $e';
      notifyListeners();
    }
  }

  Future<Solicitud?> enviarSolicitud({
    required String descripcion,
    required String referencia,
    required String precioRaw,
  }) async {
    if (descripcion.trim().isEmpty) {
      _errorMessage = 'Por favor describe el problema o requerimiento';
      notifyListeners();
      return null;
    }

    if (_categoriaSeleccionadaId == null) {
      _errorMessage = 'Por favor selecciona una categoría';
      notifyListeners();
      return null;
    }

    double? precio;
    if (precioRaw.trim().isNotEmpty) {
      precio = double.tryParse(precioRaw.trim().replaceAll(',', '.'));
      if (precio == null || precio <= 0) {
        _errorMessage = 'Ingresa un presupuesto referencial válido';
        notifyListeners();
        return null;
      }
    }

    _enviando = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final catNombre = _categorias
          .where((c) => c.idCategoria == _categoriaSeleccionadaId)
          .map((c) => c.nombre)
          .firstOrNull ?? 'Servicio General';

      final sol = await ApiService.crearSolicitud(
        idCategoria: _categoriaSeleccionadaId!,
        nombreCategoria: catNombre,
        descripcion: descripcion.trim(),
        distrito: _distrito,
        referenciaDireccion: referencia.trim().isNotEmpty ? referencia.trim() : null,
        latitud: _latitud,
        longitud: _longitud,
        precioPactado: precio,
      );
      _enviando = false;
      _successMessage = sol.estado == 'PENDIENTE_SYNC'
          ? 'Solicitud guardada sin conexión. Se sincronizará automáticamente al volver la red.'
          : 'Solicitud creada con éxito';
      notifyListeners();
      return sol;
    } catch (e) {
      _enviando = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }
}
