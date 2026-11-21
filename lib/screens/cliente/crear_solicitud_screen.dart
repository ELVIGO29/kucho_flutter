import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class CrearSolicitudScreen extends StatefulWidget {
  final Categoria? categoriaPrevia;

  const CrearSolicitudScreen({super.key, this.categoriaPrevia});

  @override
  State<CrearSolicitudScreen> createState() => _CrearSolicitudScreenState();
}

class _CrearSolicitudScreenState extends State<CrearSolicitudScreen> {
  final _descripcionController = TextEditingController();
  final _referenciaController = TextEditingController();
  final _precioController = TextEditingController();

  List<Categoria> _categorias = [];
  String? _categoriaSeleccionadaId;
  String _distrito = 'Trujillo';
  bool _cargando = false;
  bool _enviando = false;

  final List<String> _distritos = [
    'Trujillo',
    'Víctor Larco Herrera',
    'Huanchaco',
    'La Esperanza',
    'El Porvenir',
    'Florencia de Mora',
    'Moche',
    'Salaverry',
    'Laredo'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.categoriaPrevia != null) {
      _categoriaSeleccionadaId = widget.categoriaPrevia!.idCategoria;
    }
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    setState(() => _cargando = true);
    try {
      final list = await ApiService.listarCategorias();
      setState(() {
        _categorias = list.where((c) => c.activo).toList();
        if (_categoriaSeleccionadaId == null && _categorias.isNotEmpty) {
          _categoriaSeleccionadaId = _categorias.first.idCategoria;
        }
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
    }
  }

  Future<void> _crearSolicitud() async {
    final desc = _descripcionController.text.trim();
    if (_categoriaSeleccionadaId == null || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Describe el problema que requieres solucionar')),
      );
      return;
    }

    setState(() => _enviando = true);

    try {
      double? precio;
      if (_precioController.text.trim().isNotEmpty) {
        precio = double.tryParse(_precioController.text.trim());
      }

      await ApiService.crearSolicitud(
        idCategoria: _categoriaSeleccionadaId!,
        descripcion: desc,
        distrito: _distrito,
        referenciaDireccion: _referenciaController.text.trim().isEmpty ? null : _referenciaController.text.trim(),
        precioPactado: precio,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Solicitud publicada en la bolsa de trabajo'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _enviando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Solicitar Técnico'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _cargando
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
                      initialValue: _categoriaSeleccionadaId,
                      decoration: const InputDecoration(),
                      items: _categorias
                          .map((c) => DropdownMenuItem(
                                value: c.idCategoria,
                                child: Text('${c.icono ?? '🛠️'} ${c.nombre}'),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _categoriaSeleccionadaId = val),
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
                      initialValue: _distrito,
                      decoration: const InputDecoration(),
                      items: _distritos
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _distrito = val);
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
                      onPressed: _enviando ? null : _crearSolicitud,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6F00),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: _enviando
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
  }
}
