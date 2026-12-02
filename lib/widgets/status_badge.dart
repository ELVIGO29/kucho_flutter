import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, text, label) = _obtenerColoresEstado(status.toUpperCase());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  /// Colores alineados exactamente con Kotlin (ClienteHomeScreen.obtenerColoresEstado)
  (Color, Color, String) _obtenerColoresEstado(String estado) {
    return switch (estado) {
      'ABIERTO' => (const Color(0xFFEEF2FF), const Color(0xFF4F46E5), 'ABIERTO'),
      'PENDIENTE' => (const Color(0xFFFEF3C7), const Color(0xFFD97706), 'PENDIENTE'),
      'ASIGNADO' || 'ACEPTADO' => (const Color(0xFFDBEAFE), const Color(0xFF2563EB), estado),
      'EN_PROGRESO' || 'EN_CAMINO' => (const Color(0xFFFEF3C7), const Color(0xFFD97706), 'EN PROGRESO'),
      'FINALIZADO' || 'CONCLUIDO' => (const Color(0xFFD1FAE5), const Color(0xFF059669), 'FINALIZADO'),
      'CANCELADO' => (const Color(0xFFFEE2E2), const Color(0xFFDC2626), 'CANCELADO'),
      'PENDIENTE_SYNC' => (const Color(0xFFFFF7ED), const Color(0xFFEA580C), 'SYNC PENDIENTE'),
      _ => (const Color(0xFFF1F5F9), const Color(0xFF64748B), estado),
    };
  }
}
