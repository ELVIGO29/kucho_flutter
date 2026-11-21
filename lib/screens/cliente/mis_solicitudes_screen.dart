import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../models/models.dart';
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
  List<Solicitud> _solicitudes = [];
  Map<String, List<Negociacion>> _negociacionesPorSolicitud = {};
  final Map<String, bool> _procesandoNegociacion = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarSolicitudes();
  }

  Future<void> _cargarSolicitudes() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.obtenerMisSolicitudes();
      final Map<String, List<Negociacion>> negsMap = {};

      // Cargar negociaciones para las solicitudes ABIERTAS o PENDIENTES
      final solicitudesAbiertas = list.where(
        (s) => s.estado.toUpperCase() == 'ABIERTO' || s.estado.toUpperCase() == 'PENDIENTE',
      );

      await Future.wait(
        solicitudesAbiertas.map((sol) async {
          try {
            final negs = await ApiService.obtenerNegociacionesPorSolicitud(sol.idSolicitud);
            negsMap[sol.idSolicitud] = negs;
          } catch (_) {
            negsMap[sol.idSolicitud] = [];
          }
        }),
      );

      if (mounted) {
        setState(() {
          _solicitudes = list;
          _negociacionesPorSolicitud = negsMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _aceptarOferta(Negociacion neg) async {
    setState(() => _procesandoNegociacion[neg.idNegociacion] = true);
    try {
      await ApiService.aceptarNegociacion(neg.idNegociacion);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Técnico ${neg.nombreTecnico} asignado exitosamente!'),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      await _cargarSolicitudes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al aceptar: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _procesandoNegociacion[neg.idNegociacion] = false);
      }
    }
  }

  Future<void> _contraofertar(Negociacion neg, double nuevoPrecio) async {
    setState(() => _procesandoNegociacion[neg.idNegociacion] = true);
    try {
      await ApiService.contraofertar(neg.idNegociacion, nuevoPrecio);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Contraoferta de S/ ${nuevoPrecio.toStringAsFixed(2)} enviada al técnico!'),
            backgroundColor: const Color(0xFF4F46E5),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      await _cargarSolicitudes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al contraofertar: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _procesandoNegociacion[neg.idNegociacion] = false);
      }
    }
  }

  Future<void> _rechazarOferta(Negociacion neg) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Rechazar Oferta'),
        content: Text(
          '¿Deseas rechazar la oferta de ${neg.nombreTecnico} por S/ ${neg.precioActual.toStringAsFixed(2)}?',
        ),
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

    setState(() => _procesandoNegociacion[neg.idNegociacion] = true);
    try {
      await ApiService.rechazarNegociacion(neg.idNegociacion);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Oferta rechazada'),
            backgroundColor: Color(0xFF64748B),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      await _cargarSolicitudes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al rechazar: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _procesandoNegociacion[neg.idNegociacion] = false);
      }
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
      try {
        await ApiService.cancelarSolicitud(id);
        _cargarSolicitudes();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: const Color(0xFFEF4444),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Mis Solicitudes y Servicios', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: Navigator.of(context).canPop(),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : _solicitudes.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📋', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 16),
                        const Text(
                          'No tienes solicitudes',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Aún no has solicitado ningún servicio técnico. ¡Pide uno ahora!',
                          style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const CrearSolicitudScreen()))
                              .then((_) => _cargarSolicitudes()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6366F1),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('+ Nueva Solicitud', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargarSolicitudes,
                  color: const Color(0xFF6366F1),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _solicitudes.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildHeaderCard();
                      }
                      final sol = _solicitudes[index - 1];
                      return _buildSolicitudItem(sol);
                    },
                  ),
                ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seguimiento y Cotizaciones',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Negocia ofertas y rastrea a tu técnico en tiempo real',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const CrearSolicitudScreen()))
                .then((_) => _cargarSolicitudes()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('+ Nueva', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSolicitudItem(Solicitud sol) {
    final estadoUpper = sol.estado.toUpperCase();
    final esAsignadoOEnCurso =
        estadoUpper == 'ASIGNADO' || estadoUpper == 'ACEPTADO' || estadoUpper == 'EN_PROGRESO' || estadoUpper == 'FINALIZADO';
    final esAbierto = estadoUpper == 'ABIERTO' || estadoUpper == 'PENDIENTE';
    final negociaciones = _negociacionesPorSolicitud[sol.idSolicitud] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Tarjeta principal de la Solicitud
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sol.nombreCategoria,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                      StatusBadge(status: sol.estado),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    sol.descripcion,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF334155), height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '📍 ${sol.distrito}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                        ),
                      ),
                      if (sol.fechaCreacion.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '📅 ${sol.fechaCreacion.length >= 10 ? sol.fechaCreacion.substring(0, 10) : sol.fechaCreacion}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                          ),
                        ),
                      if (sol.precioPactado != null && sol.precioPactado! > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '💰 S/ ${sol.precioPactado!.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Si está abierta, botón para cancelar si el cliente lo desea
                  if (esAbierto) ...[
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () => _cancelar(sol.idSolicitud),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE11D48),
                        side: const BorderSide(color: Color(0xFFFDA4AF)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        minimumSize: const Size.fromHeight(36),
                      ),
                      child: const Text('Cancelar Solicitud', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],

                  // Si está finalizado y no reseñado, botón para calificar
                  if (estadoUpper == 'FINALIZADO') ...[
                    const SizedBox(height: 14),
                    if (sol.puntuacionResena == null)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => CrearResenaScreen(solicitud: sol)),
                          ).then((_) => _cargarSolicitudes());
                        },
                        icon: const Icon(Icons.star_rounded, size: 18),
                        label: const Text('Calificar Servicio del Técnico'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(40),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Color(0xFFD97706), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Calificado con ${sol.puntuacionResena} estrellas',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFD97706)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),

          // 2. Tarjeta de Seguimiento en Vivo SOLO si el servicio ya fue asignado o está en curso/finalizado
          if (esAsignadoOEnCurso) ...[
            const SizedBox(height: 8),
            SeguimientoServicioCard(
              solicitud: sol,
              esTecnico: false,
              onCalificar: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => CrearResenaScreen(solicitud: sol)),
                ).then((_) => _cargarSolicitudes());
              },
            ),
          ],

          // 3. Centro de Negociación y Ofertas de Técnicos si la solicitud está ABIERTA
          if (esAbierto) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                '🤝 Ofertas Recibidas (${negociaciones.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),

            if (negociaciones.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  children: [
                    Text('⏳', style: TextStyle(fontSize: 26)),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buscando técnicos en Trujillo...',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Tu solicitud es visible en la bolsa de trabajo. Te notificaremos al recibir cotizaciones.',
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...negociaciones.map((neg) {
                return NegociacionDinamicaCard(
                  negociacion: neg,
                  esCliente: true,
                  precioInicial: sol.precioPactado,
                  procesando: _procesandoNegociacion[neg.idNegociacion] == true,
                  onAceptar: () => _aceptarOferta(neg),
                  onContraofertar: (nuevoPrecio) => _contraofertar(neg, nuevoPrecio),
                  onRechazar: () => _rechazarOferta(neg),
                  onVerPerfilTecnico: () => _verDetallesTecnico(neg),
                );
              }),
          ],
        ],
      ),
    );
  }
}
