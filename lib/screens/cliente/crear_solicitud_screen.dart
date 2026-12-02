import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/crear_solicitud_viewmodel.dart';

class CrearSolicitudScreen extends StatefulWidget {
  final Categoria? categoriaPrevia;

  const CrearSolicitudScreen({super.key, this.categoriaPrevia});

  @override
  State<CrearSolicitudScreen> createState() => _CrearSolicitudScreenState();
}

class _CrearSolicitudScreenState extends State<CrearSolicitudScreen> {
  late final CrearSolicitudViewModel _viewModel;
  final _descripcionController = TextEditingController();
  final _referenciaController = TextEditingController();
  final _precioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = CrearSolicitudViewModel();
    _viewModel.cargarCategorias(categoriaPrevia: widget.categoriaPrevia);
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _referenciaController.dispose();
    _precioController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _crearSolicitud() async {
    final sol = await _viewModel.enviarSolicitud(
      descripcion: _descripcionController.text,
      referencia: _referenciaController.text,
      precioRaw: _precioController.text,
    );

    if (!mounted) return;

    if (sol != null) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.successMessage ?? '✅ Solicitud publicada en la bolsa de trabajo'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage!),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Solicitar Técnico'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: _viewModel.cargando
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6F00)))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Selección de Categoría
                        const Text('Categoría del Servicio *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _viewModel.categoriaSeleccionadaId,
                          decoration: const InputDecoration(),
                          items: _viewModel.categorias
                              .map((c) => DropdownMenuItem(
                                    value: c.idCategoria,
                                    child: Text('${c.icono ?? '🛠️'} ${c.nombre}'),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) _viewModel.setCategoria(val);
                          },
                        ),
                        const SizedBox(height: 16),

                        // Descripción del problema
                        const Text('¿Qué problema necesitas resolver? *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _descripcionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Ej. Fuga de agua en el lavatorio de la cocina, necesito cambio de empaquetadura urgente...',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Distrito
                        const Text('Distrito (Trujillo) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _viewModel.distrito,
                          decoration: const InputDecoration(),
                          items: _viewModel.distritos
                              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) _viewModel.setDistrito(val);
                          },
                        ),
                        const SizedBox(height: 16),

                        // Dirección / Referencia
                        const Text('Dirección / Referencia de llegada', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _referenciaController,
                          decoration: const InputDecoration(hintText: 'Ej. Calle Pizarro 340, frente al parque'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _viewModel.buscandoUbicacion
                              ? null
                              : () async {
                                  final dir = await _viewModel.capturarUbicacionActual();
                                  if (!context.mounted) return;
                                  if (dir != null && _referenciaController.text.trim().isEmpty) {
                                    _referenciaController.text = dir;
                                  } else if (_viewModel.errorMessage != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(_viewModel.errorMessage!),
                                        backgroundColor: const Color(0xFFEF4444),
                                      ),
                                    );
                                  }
                                },
                          icon: _viewModel.buscandoUbicacion
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location_rounded, size: 18, color: Color(0xFF6366F1)),
                          label: Text(
                            _viewModel.buscandoUbicacion
                                ? 'Obteniendo GPS...'
                                : (_viewModel.latitud != null
                                    ? 'Ubicación GPS capturada'
                                    : 'Usar mi ubicación actual (GPS)'),
                            style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF6366F1)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF6366F1)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                        if (_viewModel.latitud != null && _viewModel.longitud != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'GPS: ${_viewModel.direccionDetectada ?? ''} (${_viewModel.latitud!.toStringAsFixed(5)}, ${_viewModel.longitud!.toStringAsFixed(5)})',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF10B981), fontWeight: FontWeight.w600),
                          ),
                        ],
                        const SizedBox(height: 16),

                        // Presupuesto estimado
                        const Text('Presupuesto Inicial Ofrecido (S/)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _precioController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            hintText: 'Ej. 50.00 (opcional)',
                            prefixText: 'S/ ',
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Botón Publicar
                        ElevatedButton(
                          onPressed: _viewModel.enviando ? null : _crearSolicitud,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF6F00),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: _viewModel.enviando
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Publicar Solicitud de Servicio', style: TextStyle(fontSize: 15)),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
