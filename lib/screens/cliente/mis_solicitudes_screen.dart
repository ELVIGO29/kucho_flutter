import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/mis_solicitudes_viewmodel.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/skeleton_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/seguimiento_servicio_card.dart';
import '../../widgets/negociacion_dinamica_card.dart';
import 'crear_solicitud_screen.dart';
import 'crear_resena_screen.dart';

class MisSolicitudesScreen extends StatefulWidget {
  const MisSolicitudesScreen({super.key});

  @override
  State<MisSolicitudesScreen> createState() => _MisSolicitudesScreenState();
}

class _MisSolicitudesScreenState extends State<MisSolicitudesScreen> {
  late final MisSolicitudesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MisSolicitudesViewModel();
    _viewModel.cargarSolicitudes();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _aceptarOferta(Negociacion neg) async {
    final ok = await _viewModel.aceptarOferta(neg);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Técnico ${neg.nombreTecnico} asignado exitosamente!'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage!),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _contraofertar(Negociacion neg, double nuevoPrecio) async {
    final ok = await _viewModel.contraofertar(neg, nuevoPrecio);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Contraoferta de S/ ${nuevoPrecio.toStringAsFixed(2)} enviada al técnico!'),
          backgroundColor: const Color(0xFF4F46E5),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage!),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _rechazarOferta(Negociacion neg) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Rechazar Oferta'),
        content: Text('¿Deseas rechazar la oferta de S/ ${neg.precioActual.toStringAsFixed(2)} del técnico ${neg.nombreTecnico}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Rechazar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (conf != true) return;

    final ok = await _viewModel.rechazarOferta(neg);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Oferta rechazada'),
          backgroundColor: Color(0xFF64748B),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage!),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _cancelar(String id) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancelar Solicitud'),
        content: const Text('¿Estás seguro de que deseas cancelar este servicio?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Sí, cancelar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (conf == true) {
      final ok = await _viewModel.cancelarSolicitud(id);
      if (!mounted) return;
      if (!ok && _viewModel.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_viewModel.errorMessage!),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _verDetallesTecnico(Negociacion neg) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
              ),
              child: Center(
                child: Text(
                  neg.nombreTecnico.isNotEmpty ? neg.nombreTecnico[0].toUpperCase() : 'T',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              neg.nombreTecnico,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified, color: Color(0xFF10B981), size: 16),
                SizedBox(width: 4),
                Text(
                  'Técnico Certificado Kucho',
                  style: TextStyle(fontSize: 13, color: Color(0xFF059669), fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const Column(
                    children: [
                      Text('4.9 ★', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFD97706))),
                      Text('Calificación', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                  Container(height: 30, width: 1, color: const Color(0xFFCBD5E1)),
                  Column(
                    children: [
                      Text(
                        'S/ ${neg.precioActual.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                      const Text('Cotización', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _aceptarOferta(neg);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Aceptar Oferta de este Técnico', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: const Text('Mis Solicitudes y Servicios', style: TextStyle(fontWeight: FontWeight.bold)),
            automaticallyImplyLeading: Navigator.of(context).canPop(),
            elevation: 0,
            backgroundColor: Colors.white,
          ),
          body: Column(
            children: [
              const OfflineBanner(),
              Expanded(
                child: _viewModel.isLoading
                    ? const SkeletonList(itemCount: 4)
                    : _viewModel.solicitudes.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.assignment_outlined,
                                      size: 40,
                                      color: Color(0xFF6366F1),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No tienes solicitudes',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Pide un técnico a domicilio para gasfitería, electricidad o cerrajería.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => const CrearSolicitudScreen()),
                                      ).then((_) => _viewModel.cargarSolicitudes());
                                    },
                                    icon: const Icon(Icons.add, color: Colors.white),
                                    label: const Text('Solicitar Técnico Ahora', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6366F1),
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => _viewModel.cargarSolicitudes(),
                            color: const Color(0xFF6366F1),
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _viewModel.solicitudes.length + 1,
                              separatorBuilder: (_, _) => const SizedBox(height: 16),
                              itemBuilder: (ctx, index) {
                                if (index == _viewModel.solicitudes.length) {
                                  return PaginationBar(
                                    currentPage: _viewModel.currentPage,
                                    hasNextPage: _viewModel.hasNextPage,
                                    isLoading: _viewModel.isLoading,
                                    onPrevious: _viewModel.paginaAnterior,
                                    onNext: _viewModel.paginaSiguiente,
                                  );
                                }
                                final sol = _viewModel.solicitudes[index];
                                final ofertas = _viewModel.negociacionesPorSolicitud[sol.idSolicitud] ?? [];
                                final esAbierta = sol.estado.toUpperCase() == 'ABIERTO' || sol.estado.toUpperCase() == 'PENDIENTE';

                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: esAbierta && ofertas.isNotEmpty
                                          ? const Color(0xFF6366F1).withValues(alpha: 0.35)
                                          : const Color(0xFFF1F5F9),
                                      width: esAbierta && ofertas.isNotEmpty ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              sol.nombreCategoria.toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF6366F1),
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            StatusBadge(status: sol.estado),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          sol.descripcion,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                                            const SizedBox(width: 4),
                                            Text(
                                              sol.distrito,
                                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                            ),
                                            if (sol.precioPactado != null) ...[
                                              const Spacer(),
                                              Text(
                                                'S/ ${sol.precioPactado!.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF10B981),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (esAbierta && ofertas.isNotEmpty) ...[
                                          const SizedBox(height: 14),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF8FAFC),
                                              borderRadius: BorderRadius.circular(12),
                                              border: const Border(
                                                left: BorderSide(color: Color(0xFF6366F1), width: 4),
                                              ),
                                            ),
                                            padding: const EdgeInsets.all(12),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFEEF2FF),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: Text(
                                                        '${ofertas.length} OFERTA${ofertas.length > 1 ? 'S' : ''}',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: Color(0xFF6366F1),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        'Para: ${sol.nombreCategoria} — ${sol.descripcion}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                          color: Color(0xFF334155),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                ...ofertas.map((neg) {
                                                  final isBusy = _viewModel.procesandoNegociacion[neg.idNegociacion] ?? false;
                                                  return NegociacionDinamicaCard(
                                                    negociacion: neg,
                                                    esCliente: true,
                                                    procesando: isBusy,
                                                    onAceptar: isBusy ? () {} : () => _aceptarOferta(neg),
                                                    onContraofertar: isBusy ? (_) {} : (p) => _contraofertar(neg, p),
                                                    onRechazar: isBusy ? () {} : () => _rechazarOferta(neg),
                                                    onVerPerfilTecnico: () => _verDetallesTecnico(neg),
                                                  );
                                                }),
                                              ],
                                            ),
                                          ),
                                        ],
                                        if (['ASIGNADO', 'EN_CAMINO', 'EN_PROCESO'].contains(sol.estado.toUpperCase())) ...[
                                          const SizedBox(height: 14),
                                          SeguimientoServicioCard(solicitud: sol),
                                        ],
                                        if (sol.estado.toUpperCase() == 'FINALIZADO' && sol.puntuacionResena == null) ...[
                                          const SizedBox(height: 14),
                                          SizedBox(
                                            width: double.infinity,
                                            child: OutlinedButton.icon(
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) => CrearResenaScreen(solicitud: sol),
                                                  ),
                                                ).then((_) => _viewModel.cargarSolicitudes());
                                              },
                                              icon: const Icon(Icons.star_outline, size: 18),
                                              label: const Text('Calificar Servicio'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: const Color(0xFFD97706),
                                                side: const BorderSide(color: Color(0xFFFBBF24)),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (esAbierta && ofertas.isEmpty) ...[
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Row(
                                                children: [
                                                  SizedBox(
                                                    width: 14,
                                                    height: 14,
                                                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF6366F1)),
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Buscando técnicos cercanos...',
                                                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                                  ),
                                                ],
                                              ),
                                              TextButton(
                                                onPressed: () => _cancelar(sol.idSolicitud),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: const Color(0xFFEF4444),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                                ),
                                                child: const Text('Cancelar', style: TextStyle(fontSize: 12)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
