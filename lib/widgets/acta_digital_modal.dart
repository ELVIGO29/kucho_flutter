import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../core/services/api_service.dart';

class SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;

  SignaturePainter({required this.strokes, required this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    if (currentStroke.length >= 2) {
      final path = Path()..moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (int i = 1; i < currentStroke.length; i++) {
        path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SignaturePainter oldDelegate) => true;
}

class ActaDigitalModal extends StatefulWidget {
  final Solicitud solicitud;
  final VoidCallback onFinalizadoExito;

  const ActaDigitalModal({
    super.key,
    required this.solicitud,
    required this.onFinalizadoExito,
  });

  @override
  State<ActaDigitalModal> createState() => _ActaDigitalModalState();
}

class _ActaDigitalModalState extends State<ActaDigitalModal> {
  final TextEditingController _obsController = TextEditingController(
    text: 'Servicio realizado a entera satisfacción. Se realizaron las pruebas de funcionamiento.',
  );

  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  bool _guardando = false;

  bool get _tieneFirma => _strokes.isNotEmpty || _currentStroke.isNotEmpty;

  void _limpiarFirma() {
    setState(() {
      _strokes.clear();
      _currentStroke.clear();
    });
  }

  Future<void> _guardarActa() async {
    if (!_tieneFirma || _guardando) return;

    setState(() => _guardando = true);

    try {
      final now = DateTime.now();
      final fechaStr = DateFormat('dd/MM/yyyy HH:mm').format(now);
      final puntosCount = _strokes.fold<int>(0, (sum, s) => sum + s.length) + _currentStroke.length;

      // 1. Guardar en Firebase Cloud Firestore (REST API)
      await ApiService.registrarActaFirestore(
        idSolicitud: widget.solicitud.idSolicitud,
        nombreCliente: widget.solicitud.nombreCliente ?? 'Cliente',
        categoria: widget.solicitud.nombreCategoria,
        distrito: widget.solicitud.distrito,
        montoPactado: widget.solicitud.precioPactado ?? 0.0,
        observaciones: _obsController.text,
        fechaConformidad: fechaStr,
        trazosFirma: puntosCount,
      );

      // 2. Finalizar en Backend Spring Boot
      await ApiService.actualizarEstadoSolicitud(widget.solicitud.idSolicitud, 'FINALIZADO');

      if (mounted) {
        Navigator.of(context).pop();
        widget.onFinalizadoExito();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Acta de Conformidad y Firma Digital registradas con éxito'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 650),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6F00).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ACTA DIGITAL',
                        style: TextStyle(color: Color(0xFFFF6F00), fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Firebase Sync',
                        style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: _guardando ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Text(
              'Acta de Conformidad y Entrega',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            const Text(
              'El cliente certifica la culminación conforme del servicio técnico brindado.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tarjeta de Resumen
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow('Cliente', widget.solicitud.nombreCliente ?? 'Cliente'),
                          _buildDetailRow('Servicio', widget.solicitud.nombreCategoria),
                          _buildDetailRow('Distrito', widget.solicitud.distrito),
                          if (widget.solicitud.precioPactado != null) ...[
                            const Divider(height: 12),
                            _buildDetailRow(
                              'Monto Acordado',
                              'S/ ${widget.solicitud.precioPactado!.toStringAsFixed(2)}',
                              isBold: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Observaciones del Servicio',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF334155)),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _obsController,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12),
                      decoration: const InputDecoration(hintText: 'Detalle de pruebas...'),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Text('✍️', style: TextStyle(fontSize: 14)),
                            SizedBox(width: 6),
                            Text('Firma del Cliente', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        if (_tieneFirma)
                          TextButton.icon(
                            onPressed: _limpiarFirma,
                            icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
                            label: const Text('Limpiar', style: TextStyle(color: Color(0xFFEF4444), fontSize: 11)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Canvas de Firma
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCFDFE),
                          border: Border.all(color: _tieneFirma ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1), width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanStart: (details) {
                            setState(() {
                              _currentStroke = [details.localPosition];
                            });
                          },
                          onPanUpdate: (details) {
                            setState(() {
                              _currentStroke.add(details.localPosition);
                            });
                          },
                          onPanEnd: (details) {
                            setState(() {
                              if (_currentStroke.isNotEmpty) {
                                _strokes.add(List.from(_currentStroke));
                                _currentStroke.clear();
                              }
                            });
                          },
                          child: Stack(
                            children: [
                              CustomPaint(
                                size: Size.infinite,
                                painter: SignaturePainter(strokes: _strokes, currentStroke: _currentStroke),
                              ),
                              if (!_tieneFirma)
                                const Center(
                                  child: Text(
                                    'Dibuja la firma aquí con el dedo...',
                                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _guardando ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancelar', style: TextStyle(color: Color(0xFF64748B))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: (_tieneFirma && !_guardando) ? _guardarActa : null,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6F00)),
                    child: _guardando
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Registrar Acta y Finalizar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isBold ? const Color(0xFF166534) : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
