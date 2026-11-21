import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';

class BolsaTrabajosScreen extends StatefulWidget {
  final VoidCallback? onIrBilletera;

  const BolsaTrabajosScreen({super.key, this.onIrBilletera});

  @override
  State<BolsaTrabajosScreen> createState() => _BolsaTrabajosScreenState();
}

class _BolsaTrabajosScreenState extends State<BolsaTrabajosScreen> {
  List<Solicitud> _todas = [];
  List<Solicitud> _filtradas = [];
  Billetera? _billetera;
  TecnicoPerfil? _perfil;
  bool _isLoading = true;
  bool _isProcessing = false;
  String _filtroDistrito = '';

  final Map<String, TextEditingController> _ofertaControllers = {};
  final Map<String, Negociacion?> _negociaciones = {};

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  @override
  void dispose() {
    for (var ctrl in _ofertaControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _cargarTodo() async {
    setState(() => _isLoading = true);
    try {
      final perfilFuture = ApiService.obtenerPerfilTecnico();
      final billeteraFuture = ApiService.obtenerBilletera();
      final solsFuture = ApiService.obtenerSolicitudesDisponibles();

      final results = await Future.wait([
        perfilFuture,
        billeteraFuture,
        solsFuture,
      ]);

      _perfil = results[0] as TecnicoPerfil;
      _billetera = results[1] as Billetera;
      _todas = results[2] as List<Solicitud>;

      _aplicarFiltro();

      // Cargar negociaciones para cada solicitud
      for (var sol in _todas) {
        if (!_ofertaControllers.containsKey(sol.idSolicitud)) {
          _ofertaControllers[sol.idSolicitud] = TextEditingController(
            text: (sol.precioPactado != null && sol.precioPactado! > 0)
                ? sol.precioPactado!.toStringAsFixed(2)
                : '',
          );
        }
        ApiService.obtenerMiNegociacion(sol.idSolicitud).then((neg) {
          if (mounted) {
            setState(() {
              _negociaciones[sol.idSolicitud] = neg;
            });
          }
        });
      }

      if (mounted) setState(() => _isLoading = false);
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _aplicarFiltro() {
    if (_filtroDistrito.trim().isEmpty) {
      _filtradas = List.from(_todas);
    } else {
      final query = _filtroDistrito.trim().toLowerCase();
      _filtradas = _todas.where((s) => s.distrito.toLowerCase().contains(query)).toList();
    }
  }

  void _mostrarModalConfirmacionDescuento({
    required Solicitud sol,
    required double monto,
    required String tipoOperacion, // 'OFERTA' | 'BASE' | 'ACEPTAR_CONTRAOFERTA'
    String? idNegociacion,
  }) {
    final comision = monto * 0.12;
    final gananciaNeta = monto - comision;
    final saldoActual = _billetera?.saldoActual ?? 0.0;
    final saldoRestante = saldoActual - comision;
    final saldoInsuficiente = saldoActual < comision;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF6366F1), size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tipoOperacion == 'OFERTA' ? 'Confirmar Oferta al Cliente' : 'Aceptar Servicio Técnico',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          'Servicio de ${sol.nombreCategoria}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Alerta de comisión de billetera
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ℹ️', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kucho aplica una comisión fija del 12% por servicio pactado. El importe se descontará automáticamente de tu billetera al confirmarse el trabajo.',
                        style: TextStyle(fontSize: 12, color: Colors.amber.shade900, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Desglose Financiero
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _buildDesgloseRow('Monto propuesto:', 'S/ ${monto.toStringAsFixed(2)}', isBold: true),
                    const SizedBox(height: 8),
                    _buildDesgloseRow('Comisión Kucho (12%):', '- S/ ${comision.toStringAsFixed(2)}', color: const Color(0xFFEF4444)),
                    const Divider(height: 16),
                    _buildDesgloseRow('Ganancia neta estimada:', 'S/ ${gananciaNeta.toStringAsFixed(2)}', color: const Color(0xFF10B981), isBold: true),
                    const SizedBox(height: 8),
                    _buildDesgloseRow('Tu saldo actual en billetera:', 'S/ ${saldoActual.toStringAsFixed(2)}'),
                    const SizedBox(height: 4),
                    _buildDesgloseRow(
                      'Saldo estimado restante:',
                      'S/ ${saldoRestante.toStringAsFixed(2)}',
                      color: saldoInsuficiente ? const Color(0xFFDC2626) : const Color(0xFF475569),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (saldoInsuficiente) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Row(
                    children: [
                      const Text('❌', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Saldo insuficiente para cubrir la comisión de S/ ${comision.toStringAsFixed(2)}. Recarga tu billetera para postular.',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      if (widget.onIrBilletera != null) widget.onIrBilletera!();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('💳 Ir a Billetera a Recargar', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(ctx).pop();
                          _procesarConfirmacion(
                            sol: sol,
                            monto: monto,
                            tipoOperacion: tipoOperacion,
                            idNegociacion: idNegociacion,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Confirmar Oferta', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _procesarConfirmacion({
    required Solicitud sol,
    required double monto,
    required String tipoOperacion,
    String? idNegociacion,
  }) async {
    setState(() => _isProcessing = true);
    try {
      if (tipoOperacion == 'OFERTA' || tipoOperacion == 'BASE' || tipoOperacion == 'ACEPTAR_CONTRAOFERTA') {
        final neg = await ApiService.ofertarComoTecnico(sol.idSolicitud, monto);
        if (mounted) {
          setState(() {
            _negociaciones[sol.idSolicitud] = neg;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tipoOperacion == 'ACEPTAR_CONTRAOFERTA'
                  ? '✅ ¡Has aceptado el precio del cliente de S/ ${monto.toStringAsFixed(2)}!'
                  : '✅ ¡Oferta enviada! Esperando a que el cliente revise y asigne.'),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
        _cargarTodo();
      }
    }
  }

  void _dialogoContraofertar(Solicitud sol, Negociacion neg) {
    final ctrl = TextEditingController(text: neg.precioActual.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Enviar Contraoferta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ingresa tu propuesta económica en Soles (S/):',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                prefixText: 'S/ ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final monto = double.tryParse(ctrl.text.trim());
              if (monto == null || monto <= 0) return;
              Navigator.of(ctx).pop();
              try {
                final updated = await ApiService.ofertarComoTecnico(sol.idSolicitud, monto);
                if (mounted) {
                  setState(() => _negociaciones[sol.idSolicitud] = updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ Contraoferta de S/ ${monto.toStringAsFixed(2)} enviada al cliente'),
                      backgroundColor: const Color(0xFF10B981),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), foregroundColor: Colors.white),
            child: const Text('Enviar Propuesta'),
          ),
        ],
      ),
    );
  }

  Widget _buildDesgloseRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: const Color(0xFF475569),
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dniVerificado = _perfil?.dniVerificado == true;
    final saldoActual = _billetera?.saldoActual ?? 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Bolsa de Trabajos',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : RefreshIndicator(
              onRefresh: _cargarTodo,
              color: const Color(0xFF6366F1),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Barra de búsqueda y filtro por distrito
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    color: Colors.white,
                    elevation: 1.5,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              onChanged: (val) {
                                setState(() {
                                  _filtroDistrito = val;
                                  _aplicarFiltro();
                                });
                              },
                              decoration: const InputDecoration(
                                hintText: 'Filtrar por distrito...',
                                prefixIcon: Icon(Icons.search_rounded, size: 20),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: _cargarTodo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6366F1),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            child: const Text('↺ Actualizar', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Alerta de DNI no verificado
                  if (!dniVerificado && _perfil != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: const Row(
                        children: [
                          Text('⚠️', style: TextStyle(fontSize: 20)),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Debes registrar tu documento de identidad en tu perfil antes de poder postular o aceptar servicios.',
                              style: TextStyle(color: Color(0xFFDC2626), fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Saldo Disponible Banner
                  if (_billetera != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '💰 Saldo Disponible: S/ ${saldoActual.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          ElevatedButton(
                            onPressed: widget.onIrBilletera,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF6366F1),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Recargar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_filtradas.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Text(
                          'No hay trabajos disponibles con esos criterios en este momento.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ..._filtradas.map((sol) {
                      final neg = _negociaciones[sol.idSolicitud];
                      final ctrl = _ofertaControllers[sol.idSolicitud]!;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        color: Colors.white,
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Encabezado Categoría y Fecha
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2FF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      sol.nombreCategoria,
                                      style: const TextStyle(
                                        color: Color(0xFF4F46E5),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    sol.fechaCreacion.length >= 10 ? sol.fechaCreacion.substring(0, 10) : '',
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Descripción
                              Text(
                                sol.descripcion,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1E293B)),
                              ),
                              const SizedBox(height: 10),

                              // Metadatos Distrito y Referencia
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      sol.referenciaDireccion != null && sol.referenciaDireccion!.isNotEmpty
                                          ? '${sol.distrito} • Ref: ${sol.referenciaDireccion}'
                                          : sol.distrito,
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),

                              if (sol.precioPactado != null && sol.precioPactado! > 0)
                                Text(
                                  '💵 Precio base sugerido: S/ ${sol.precioPactado!.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF059669),
                                  ),
                                )
                              else
                                const Text(
                                  '💵 Sin precio definido por el cliente',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                ),

                              const Divider(height: 24),

                              // SECCIÓN DE NEGOCIACIÓN DINÁMICA
                              if (neg == null) ...[
                                const Text(
                                  'Tu oferta (S/):',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: ctrl,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    prefixText: 'S/ ',
                                    hintText: '0.00',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    isDense: true,
                                  ),
                                ),
                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: !dniVerificado || _isProcessing
                                            ? null
                                            : () {
                                                final monto = double.tryParse(ctrl.text.trim());
                                                if (monto == null || monto <= 0) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Ingresa un monto válido mayor a 0')),
                                                  );
                                                  return;
                                                }
                                                _mostrarModalConfirmacionDescuento(
                                                  sol: sol,
                                                  monto: monto,
                                                  tipoOperacion: 'OFERTA',
                                                );
                                              },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF10B981),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                        child: const Text('💬 Ofertar', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                    if (sol.precioPactado != null && sol.precioPactado! > 0) ...[
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: !dniVerificado || _isProcessing
                                              ? null
                                              : () {
                                                  _mostrarModalConfirmacionDescuento(
                                                    sol: sol,
                                                    monto: sol.precioPactado!,
                                                    tipoOperacion: 'BASE',
                                                  );
                                                },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF6366F1),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                          ),
                                          child: const Text('✅ Aceptar Base', style: TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ] else if (neg.estado == 'PENDIENTE' && neg.ultimoEnOfertar == 'TECNICO') ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text('⏳', style: TextStyle(fontSize: 20)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Oferta enviada: S/ ${neg.precioActual.toStringAsFixed(2)}',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF92400E)),
                                            ),
                                            const SizedBox(height: 2),
                                            const Text(
                                              'Esperando a que el cliente decida a qué técnico asignarle el trabajo.',
                                              style: TextStyle(fontSize: 11, color: Color(0xFFB45309)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (neg.estado == 'PENDIENTE' && neg.ultimoEnOfertar == 'CLIENTE') ...[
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
                                      Row(
                                        children: [
                                          const Text('🔔', style: TextStyle(fontSize: 20)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '¡El cliente contraofertó S/ ${neg.precioActual.toStringAsFixed(2)}!',
                                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3730A3)),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () => _mostrarModalConfirmacionDescuento(
                                                sol: sol,
                                                monto: neg.precioActual,
                                                tipoOperacion: 'ACEPTAR_CONTRAOFERTA',
                                                idNegociacion: neg.idNegociacion,
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(0xFF10B981),
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(vertical: 8),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              ),
                                              child: const Text('✅ Aceptar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => _dialogoContraofertar(sol, neg),
                                              style: OutlinedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(vertical: 8),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              ),
                                              child: const Text('💬 Contraofertar', style: TextStyle(fontSize: 11)),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          IconButton(
                                            onPressed: () async {
                                              try {
                                                await ApiService.rechazarNegociacion(neg.idNegociacion);
                                                _cargarTodo();
                                              } catch (_) {}
                                            },
                                            icon: const Icon(Icons.close, color: Colors.red),
                                            tooltip: 'Rechazar',
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (neg.estado == 'ACEPTADA') ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD1FAE5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    children: [
                                      Text('✅', style: TextStyle(fontSize: 20)),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          '¡Trabajo Asignado! Ve a la pestaña "Mis Trabajos" para atender el servicio.',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF065F46)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text('Oferta cerrada o no disponible.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
