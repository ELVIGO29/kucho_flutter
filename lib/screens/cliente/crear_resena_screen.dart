import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/crear_resena_viewmodel.dart';

class CrearResenaScreen extends StatefulWidget {
  final Solicitud solicitud;

  const CrearResenaScreen({super.key, required this.solicitud});

  @override
  State<CrearResenaScreen> createState() => _CrearResenaScreenState();
}

class _CrearResenaScreenState extends State<CrearResenaScreen> {
  late final CrearResenaViewModel _viewModel;
  final _comentarioController = TextEditingController();

  int get _estrellas => _viewModel.estrellas;
  bool get _enviando => _viewModel.enviando;

  @override
  void initState() {
    super.initState();
    _viewModel = CrearResenaViewModel();
    _viewModel.addListener(_onVmChange);
  }

  void _onVmChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onVmChange);
    _viewModel.dispose();
    _comentarioController.dispose();
    super.dispose();
  }

  Future<void> _enviarResena() async {
    final ok = await _viewModel.enviarResena(
      idSolicitud: widget.solicitud.idSolicitud,
      comentario: _comentarioController.text,
    );

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ ¡Gracias por calificar el trabajo del técnico!'),
          backgroundColor: Color(0xFF10B981),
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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Calificar Servicio'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(child: Text('⭐', style: TextStyle(fontSize: 34))),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  widget.solicitud.nombreTecnico ?? 'Técnico Especialista',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: theme.colorScheme.onSurface),
                ),
              ),
              Center(
                child: Text(
                  widget.solicitud.nombreCategoria,
                  style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  '¿Cómo calificarías la atención y el trabajo realizado?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final val = index + 1;
                  return IconButton(
                    iconSize: 36,
                    icon: Icon(
                      val <= _estrellas ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: val <= _estrellas ? const Color(0xFFFFB800) : const Color(0xFFCBD5E1),
                    ),
                    onPressed: () => _viewModel.setEstrellas(val),
                  );
                }),
              ),
              const SizedBox(height: 20),
              const Text('Comentario u opinión', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _comentarioController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Describe tu experiencia con la puntualidad, calidad y solución del técnico...',
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _enviando ? null : _enviarResena,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _enviando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Enviar Calificación', style: TextStyle(fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
