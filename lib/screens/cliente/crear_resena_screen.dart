import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class CrearResenaScreen extends StatefulWidget {
  final Solicitud solicitud;

  const CrearResenaScreen({super.key, required this.solicitud});

  @override
  State<CrearResenaScreen> createState() => _CrearResenaScreenState();
}

class _CrearResenaScreenState extends State<CrearResenaScreen> {
  int _estrellas = 5;
  final _comentarioController = TextEditingController();
  bool _enviando = false;

  Future<void> _enviarResena() async {
    final com = _comentarioController.text.trim();
    if (com.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe tu opinión del servicio')),
      );
      return;
    }

    setState(() => _enviando = true);

    try {
      await ApiService.crearResena(
        idSolicitud: widget.solicitud.idSolicitud,
        puntuacion: _estrellas,
        comentario: com,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ ¡Gracias por calificar el trabajo del técnico!'),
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
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
                ),
              ),
              Center(
                child: Text(
                  widget.solicitud.nombreCategoria,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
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
                    onPressed: () => setState(() => _estrellas = val),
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
