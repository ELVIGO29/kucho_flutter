import 'package:flutter/material.dart';
import '../models/models.dart';

/// Card de negociación y contraofertas con diseño moderno Material 3
/// Idéntico a NegociacionDinamicaSheet de Kotlin
class NegociacionDinamicaCard extends StatefulWidget {
  final Negociacion negociacion;
  final bool esCliente;
  final double? precioInicial;
  final bool procesando;
  final VoidCallback onAceptar;
  final ValueChanged<double> onContraofertar;
  final VoidCallback onRechazar;
  final VoidCallback? onVerPerfilTecnico;

  const NegociacionDinamicaCard({
    super.key,
    required this.negociacion,
    this.esCliente = true,
    this.precioInicial,
    this.procesando = false,
    required this.onAceptar,
    required this.onContraofertar,
    required this.onRechazar,
    this.onVerPerfilTecnico,
  });

  @override
  State<NegociacionDinamicaCard> createState() => _NegociacionDinamicaCardState();
}

class _NegociacionDinamicaCardState extends State<NegociacionDinamicaCard> {
  bool _mostrarInputContraoferta = false;
  late final TextEditingController _precioController;

  @override
  void initState() {
    super.initState();
    _precioController = TextEditingController(
      text: widget.negociacion.precioActual.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _precioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neg = widget.negociacion;
    final estadoNeg = neg.estado.toUpperCase();
    final esPendiente = estadoNeg == 'PENDIENTE';
    final esAceptado = estadoNeg == 'ACEPTADO' || estadoNeg == 'ACEPTADA';
    final esRechazado = estadoNeg == 'RECHAZADO' || estadoNeg == 'RECHAZADA';

    final ultimoOfertante = neg.ultimoEnOfertar.toUpperCase();
    final esMiTurno = esPendiente &&
        ((widget.esCliente && ultimoOfertante == 'TECNICO') ||
            (!widget.esCliente && ultimoOfertante == 'CLIENTE'));

    final borderColor = esAceptado
        ? const Color(0xFF10B981)
        : esRechazado
            ? const Color(0xFFE2E8F0)
            : esMiTurno
                ? const Color(0xFF6366F1)
                : const Color(0xFFE2E8F0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: (esMiTurno || esAceptado) ? 1.5 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera: Avatar, Nombre y Estado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: widget.onVerPerfilTecnico,
                    borderRadius: BorderRadius.circular(10),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: esRechazado
                                  ? [const Color(0xFF94A3B8), const Color(0xFF64748B)]
                                  : [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              neg.nombreTecnico.isNotEmpty
                                  ? neg.nombreTecnico[0].toUpperCase()
                                  : 'T',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      neg.nombreTecnico.isNotEmpty
                                          ? neg.nombreTecnico
                                          : 'Técnico Especialista',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: esRechazado
                                            ? const Color(0xFF64748B)
                                            : const Color(0xFF0F172A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (widget.onVerPerfilTecnico != null) ...[
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.north_east_rounded,
                                      size: 13,
                                      color: Color(0xFF4F46E5),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                esAceptado
                                    ? '✓ Oferta Aceptada'
                                    : esRechazado
                                        ? '✕ Oferta Rechazada'
                                        : esMiTurno
                                            ? '¡Tu turno de responder!'
                                            : 'Esperando respuesta del técnico...',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: (esMiTurno || esAceptado)
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: esAceptado
                                      ? const Color(0xFF059669)
                                      : esRechazado
                                          ? const Color(0xFF94A3B8)
                                          : esMiTurno
                                              ? const Color(0xFF4338CA)
                                              : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Badge de estado
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: esAceptado
                        ? const Color(0xFFD1FAE5)
                        : esRechazado
                            ? const Color(0xFFF1F5F9)
                            : esMiTurno
                                ? const Color(0xFFEEF2FF)
                                : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    esAceptado
                        ? '✓ Aceptada'
                        : esRechazado
                            ? '✕ Rechazada'
                            : esMiTurno
                                ? '⚡ Acción requerida'
                                : '⏳ En espera',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: esAceptado
                          ? const Color(0xFF059669)
                          : esRechazado
                              ? const Color(0xFF94A3B8)
                              : esMiTurno
                                  ? const Color(0xFF4F46E5)
                                  : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Panel de Cotización y Precios
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.precioInicial != null && widget.precioInicial! > 0)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Precio Base Sugerido',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                        Text(
                          'S/ ${widget.precioInicial!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Propuesta Actual (${ultimoOfertante == 'TECNICO' ? 'Técnico' : 'Cliente'})',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4338CA),
                        ),
                      ),
                      Text(
                        'S/ ${neg.precioActual.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Acciones: Rechazar, Contraofertar, Aceptar
            if (esMiTurno && !_mostrarInputContraoferta) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  // Botón Rechazar
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: widget.procesando ? null : widget.onRechazar,
                      icon: const Icon(Icons.close, size: 14),
                      label: const Text('Rechazar', style: TextStyle(fontSize: 11)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE11D48),
                        side: const BorderSide(color: Color(0xFFE11D48)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Botón Contraofertar
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      onPressed: widget.procesando
                          ? null
                          : () => setState(() => _mostrarInputContraoferta = true),
                      icon: const Icon(Icons.swap_horiz, size: 16),
                      label: const Text('Contraofertar', style: TextStyle(fontSize: 11)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Botón Aceptar Oferta
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      onPressed: widget.procesando ? null : widget.onAceptar,
                      icon: widget.procesando
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check, size: 16),
                      label: const Text('Aceptar', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // Input expandible para enviar contraoferta
            if (_mostrarInputContraoferta) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFC7D2FE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ingresa tu contrapropuesta (S/):',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF312E81),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _precioController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            autofocus: true,
                            decoration: InputDecoration(
                              prefixText: 'S/ ',
                              prefixStyle: const TextStyle(fontWeight: FontWeight.bold),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              fillColor: Colors.white,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF818CF8)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => setState(() => _mostrarInputContraoferta = false),
                          child: const Text('Cancelar', style: TextStyle(color: Color(0xFF64748B))),
                        ),
                        ElevatedButton(
                          onPressed: widget.procesando
                              ? null
                              : () {
                                  final val = double.tryParse(_precioController.text.trim());
                                  if (val != null && val > 0) {
                                    widget.onContraofertar(val);
                                    setState(() => _mostrarInputContraoferta = false);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Ingresa un monto válido')),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Enviar', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
