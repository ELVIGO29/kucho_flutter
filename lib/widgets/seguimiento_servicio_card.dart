import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';

/// Card de seguimiento rediseñado para coincidir con el diseño Kotlin:
/// - 3 pasos HORIZONTAL (Asignado → En Curso → Finalizado)
/// - Pulse animation en paso activo
/// - Botones WhatsApp, Llamar, Google Maps
/// - Badge de precio pactado
class SeguimientoServicioCard extends StatefulWidget {
  final Solicitud solicitud;
  final bool esTecnico;
  final VoidCallback? onCalificar;

  const SeguimientoServicioCard({
    super.key,
    required this.solicitud,
    this.esTecnico = false,
    this.onCalificar,
  });

  @override
  State<SeguimientoServicioCard> createState() => _SeguimientoServicioCardState();
}

class _SeguimientoServicioCardState extends State<SeguimientoServicioCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    // Solo pulsar si está en pasos activos (no finalizado)
    final paso = _getPasoActual();
    if (paso >= 1 && paso <= 2) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  int _getPasoActual() {
    switch (widget.solicitud.estado.toUpperCase()) {
      case 'ASIGNADO':
      case 'ACEPTADO':
        return 1;
      case 'EN_PROGRESO':
        return 2;
      case 'FINALIZADO':
        return 3;
      default:
        return 0;
    }
  }

  Future<void> _llamar(String telefono) async {
    final clean = telefono.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$clean');
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(uri);
      }
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo abrir el marcador para: $clean')),
          );
        }
      }
    }
  }

  Future<void> _abrirWhatsApp(String telefono) async {
    final clean = telefono.replaceAll(RegExp(r'[^0-9]'), '');
    final whatsappPhone = clean.length == 9 ? '51$clean' : clean;
    final urlWa = Uri.parse('https://wa.me/$whatsappPhone');
    final urlIntent = Uri.parse('whatsapp://send?phone=$whatsappPhone');

    try {
      final launched = await launchUrl(urlWa, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(urlIntent, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      try {
        await launchUrl(urlIntent, mode: LaunchMode.externalApplication);
      } catch (e) {
        try {
          final urlWeb = Uri.parse('https://api.whatsapp.com/send?phone=$whatsappPhone');
          await launchUrl(urlWeb, mode: LaunchMode.externalApplication);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('No se pudo abrir WhatsApp para el número +$whatsappPhone')),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sol = widget.solicitud;
    final pasoActual = _getPasoActual();
    final estadoUpper = sol.estado.toUpperCase();

    // Datos del contacto
    final nombreContacto = widget.esTecnico ? sol.nombreCliente : sol.nombreTecnico;
    final telefonoContacto = widget.esTecnico ? sol.telefonoCliente : sol.telefonoTecnico;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera de estado con pulse dot
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: pasoActual >= 1 && pasoActual <= 2
                              ? _pulseAnimation.value
                              : 1.0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: switch (estadoUpper) {
                                'FINALIZADO' => const Color(0xFF10B981),
                                'EN_PROGRESO' => const Color(0xFF3B82F6),
                                _ => const Color(0xFFF59E0B),
                              },
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      switch (estadoUpper) {
                        'ASIGNADO' || 'ACEPTADO' => 'Técnico Asignado',
                        'EN_PROGRESO' => 'Servicio en Curso',
                        'FINALIZADO' => 'Servicio Concluido',
                        _ => estadoUpper,
                      },
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                if (sol.precioPactado != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Pactado: S/ ${sol.precioPactado!.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF4338CA),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Stepper horizontal de 3 pasos (como Kotlin)
            Row(
              children: [
                _buildPasoItem(1, 'Asignado', pasoActual >= 1, pasoActual == 1),
                _buildLineaConectora(pasoActual >= 2),
                _buildPasoItem(2, 'En Curso', pasoActual >= 2, pasoActual == 2),
                _buildLineaConectora(pasoActual >= 3),
                _buildPasoItem(3, 'Finalizado', pasoActual >= 3, pasoActual == 3),
              ],
            ),
            const SizedBox(height: 16),

            // Datos del contacto (técnico o cliente)
            if (nombreContacto != null && nombreContacto.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          nombreContacto[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.esTecnico
                                ? 'Cliente: $nombreContacto'
                                : 'Técnico: $nombreContacto',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            telefonoContacto ?? 'Sin teléfono',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Botones de acción: Llamar y WhatsApp
                    if (telefonoContacto != null && telefonoContacto.isNotEmpty) ...[
                      InkWell(
                        onTap: () => _llamar(telefonoContacto),
                        borderRadius: BorderRadius.circular(17),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE0E7FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.call, color: Color(0xFF4338CA), size: 16),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _abrirWhatsApp(telefonoContacto),
                        borderRadius: BorderRadius.circular(17),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Color(0xFFDCFCE7),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(child: Text('💬', style: TextStyle(fontSize: 14))),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            // Geolocalización directa (Google Maps) cuando hay coordenadas GPS
            if (sol.latitud != null && sol.longitud != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 38,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(
                      'https://www.google.com/maps/search/?api=1&query=${sol.latitud},${sol.longitud}',
                    );
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  icon: const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFF4F46E5)),
                  label: const Text(
                    'Abrir ubicación en Google Maps',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4F46E5)),
                  ),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    side: const BorderSide(color: Color(0xFF4F46E5)),
                  ),
                ),
              ),
            ],

            // Botón Calificar (solo cliente, post-finalizado)
            if (!widget.esTecnico &&
                estadoUpper == 'FINALIZADO' &&
                sol.puntuacionResena == null &&
                widget.onCalificar != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: widget.onCalificar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.star, color: Colors.white, size: 16),
                  label: const Text(
                    'Calificar Atención del Técnico',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPasoItem(int numero, String titulo, bool activo, bool enCurso) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: activo ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: activo && !enCurso
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : Text(
                      '$numero',
                      style: TextStyle(
                        color: activo ? Colors.white : const Color(0xFF64748B),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: enCurso ? FontWeight.bold : FontWeight.w500,
              color: activo ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineaConectora(bool activa) {
    return Expanded(
      flex: 0,
      child: Container(
        width: 36,
        height: 3,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: activa ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(1.5),
        ),
      ),
    );
  }
}
