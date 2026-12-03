import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/mis_trabajos_viewmodel.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/seguimiento_servicio_card.dart';
import '../../widgets/acta_digital_modal.dart';

class MisTrabajosScreen extends StatefulWidget {
  const MisTrabajosScreen({super.key});

  @override
  State<MisTrabajosScreen> createState() => _MisTrabajosScreenState();
}

class _MisTrabajosScreenState extends State<MisTrabajosScreen> {
  late final MisTrabajosViewModel _viewModel;

  List<Solicitud> get _trabajos => _viewModel.trabajos;
  bool get _isLoading => _viewModel.isLoading;

  @override
  void initState() {
    super.initState();
    _viewModel = MisTrabajosViewModel();
    _viewModel.addListener(_onVmChange);
    _cargarTrabajos();
  }

  void _onVmChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onVmChange);
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _cargarTrabajos() async {
    await _viewModel.cargarTrabajos();
  }

  Future<void> _actualizarEstado(String id, String estado) async {
    final ok = await _viewModel.actualizarEstado(id, estado);
    if (!mounted) return;
    if (!ok && _viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${_viewModel.errorMessage}'), backgroundColor: const Color(0xFFEF4444)),
      );
    }
  }

  void _abrirActaDigital(Solicitud sol) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ActaDigitalModal(
        solicitud: sol,
        onFinalizadoExito: () {
          _cargarTrabajos();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6F00)))
        : _trabajos.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🔨', style: TextStyle(fontSize: 44)),
                    SizedBox(height: 12),
                    Text(
                      'Sin trabajos asignados actualmente',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Acepta solicitudes abiertas en la Bolsa de Trabajos.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _cargarTrabajos,
                color: const Color(0xFFFF6F00),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _trabajos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final sol = _trabajos[index];
                    return _buildTrabajoCard(sol);
                  },
                ),
              );
  }

  Widget _buildTrabajoCard(Solicitud sol) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      sol.nombreCategoria,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                    ),
                    StatusBadge(status: sol.estado),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  sol.descripcion,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0066FF).withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF0066FF).withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Color(0xFF0066FF)),
                      const SizedBox(width: 6),
                      Text(
                        'Cliente: ${sol.nombreCliente ?? "Cliente"}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0066FF)),
                      ),
                      const Spacer(),
                      if (sol.telefonoCliente != null)
                        Text(
                          '📞 ${sol.telefonoCliente}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0066FF)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(sol.distrito, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    if (sol.precioPactado != null) ...[
                      const Spacer(),
                      Text(
                        'S/ ${sol.precioPactado!.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF166534)),
                      ),
                    ],
                  ],
                ),

                // Botones de Avance de Estado
                if (sol.estado == 'ASIGNADO' || sol.estado == 'ACEPTADO') ...[
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => _actualizarEstado(sol.idSolicitud, 'EN_PROGRESO'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: const Text('▶ Iniciar Trabajo (En Camino / En Curso)'),
                  ),
                ],

                if (sol.estado == 'EN_PROGRESO') ...[
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () => _abrirActaDigital(sol),
                    icon: const Icon(Icons.edit_document, size: 18),
                    label: const Text('✍️ Emitir Acta y Firma Digital'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6F00),
                      minimumSize: const Size.fromHeight(46),
                    ),
                  ),
                ],

                if (sol.estado == 'FINALIZADO') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFDCFCE7)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('✨', style: TextStyle(fontSize: 16)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Servicio concluido exitosamente con Acta Digital',
                            style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        SeguimientoServicioCard(solicitud: sol, esTecnico: true),
      ],
    );
  }
}
