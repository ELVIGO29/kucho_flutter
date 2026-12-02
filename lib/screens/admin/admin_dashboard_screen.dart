import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/admin_dashboard_viewmodel.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/skeleton_card.dart';
import '../../widgets/status_badge.dart';
import '../auth/login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AdminDashboardViewModel _viewModel;
  int _currentIndex = 0;

  DashboardStats? get _stats => _viewModel.stats;
  List<Tecnico> get _tecnicos => _viewModel.tecnicos;
  List<Solicitud> get _solicitudes => _viewModel.solicitudes;
  bool get _isLoading => _viewModel.isLoading;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminDashboardViewModel();
    _viewModel.addListener(_onVmChange);
    _cargarTodo();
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

  Future<void> _cargarTodo() async {
    await _viewModel.cargarTodo();
  }

  void _cerrarSesion() async {
    await _viewModel.cerrarSesion();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _toggleVerificado(Tecnico tec) async {
    final ok = await _viewModel.toggleVerificado(tec);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tec.dniVerificado ? 'Verificación revocada' : '✅ Técnico validado con éxito'),
          backgroundColor: tec.dniVerificado ? Colors.orange : const Color(0xFF10B981),
        ),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${_viewModel.errorMessage}'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _toggleCategoria(Categoria cat) async {
    final ok = await _viewModel.toggleCategoria(cat);
    if (!mounted) return;
    if (!ok && _viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${_viewModel.errorMessage}'), backgroundColor: Colors.red),
      );
    }
  }

  void _crearCategoriaModal() {
    final nombreCtrl = TextEditingController();
    final slugCtrl = TextEditingController();
    final iconoCtrl = TextEditingController(text: '🛠️');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Nueva Categoría de Servicio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: InputDecoration(
                labelText: 'Nombre de Categoría',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                slugCtrl.text = val.toLowerCase().trim().replaceAll(' ', '-');
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: slugCtrl,
              decoration: InputDecoration(
                labelText: 'Slug (Identificador)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: iconoCtrl,
              decoration: InputDecoration(
                labelText: 'Emoji / Icono (ej. ⚡, 🧹, 🚗)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (nombreCtrl.text.trim().isNotEmpty && slugCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop();
                final ok = await _viewModel.crearCategoria(
                  nombre: nombreCtrl.text,
                  slug: slugCtrl.text,
                  icono: iconoCtrl.text,
                );
                if (!mounted) return;
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Categoría creada exitosamente'), backgroundColor: Color(0xFF10B981)),
                  );
                } else if (_viewModel.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${_viewModel.errorMessage}'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), foregroundColor: Colors.white),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildResumenTab(),
      _buildValidarTecnicosTab(),
      _buildCategoriasTab(),
      _buildSolicitudesTab(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              '✨ Kucho',
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6366F1), fontSize: 20),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'ADMIN',
                style: TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF475569)),
            tooltip: 'Recargar',
            onPressed: _cargarTodo,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: const Color(0xFF6366F1).withValues(alpha: 0.15),
        backgroundColor: Colors.white,
        elevation: 8,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF6366F1)),
            label: 'Resumen',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user_rounded, color: Color(0xFF6366F1)),
            label: 'Validar',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category_rounded, color: Color(0xFF6366F1)),
            label: 'Categorías',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded, color: Color(0xFF6366F1)),
            label: 'Solicitudes',
          ),
        ],
      ),
    );
  }

  // ─── TAB 0: Resumen ─────────────────────────────────────────────────
  Widget _buildResumenTab() {
    final s = _stats;
    final pendientes = _tecnicos.where((t) => !t.dniVerificado).toList();

    return RefreshIndicator(
      onRefresh: _cargarTodo,
      color: const Color(0xFF6366F1),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Centro de Control
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Centro de Control',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Monitoreo general de la plataforma Kucho',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Métricas (6 cards)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _buildMetricCard('Técnicos Activos', '${s?.totalTecnicosActivos ?? _tecnicos.length}', 'Registrados', Icons.engineering, const Color(0xFF4F46E5)),
                _buildMetricCard('Clientes', '${s?.totalClientesRegistrados ?? 0}', 'En la app', Icons.people, const Color(0xFF0284C7)),
                _buildMetricCard('Solicitudes Activas', '${s?.solicitudesActivas ?? 0}', 'En progreso', Icons.assignment, const Color(0xFFF97316)),
                _buildMetricCard('Completadas', '${s?.solicitudesFinalizadas ?? 0}', 'Finalizadas', Icons.check_circle, const Color(0xFF10B981)),
                _buildMetricCard('Calificación', '${(s?.calificacionPromedio ?? 0.0).toStringAsFixed(1)} ★', 'Promedio', Icons.star, const Color(0xFFEAB308)),
                _buildMetricCard('Recaudado', 'S/ ${(s?.totalRecaudado ?? 0.0).toStringAsFixed(2)}', 'Comisiones (12%)', Icons.attach_money, const Color(0xFF059669)),
              ],
            ),
            const SizedBox(height: 24),

            // Técnicos pendientes de validación
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Técnicos Pendientes de Validación',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                TextButton(
                  onPressed: () => setState(() => _currentIndex = 1),
                  child: const Text('Ver todos', style: TextStyle(color: Color(0xFF6366F1))),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (pendientes.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  children: [
                    Text('✅', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Todos los técnicos registrados están verificados.',
                        style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...pendientes.take(3).map((t) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 1,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.12),
                        child: Text(
                          t.nombre.isNotEmpty ? t.nombre[0].toUpperCase() : 'T',
                          style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(t.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text('DNI: ${t.numeroDocumento ?? "Pendiente"} • 📞 ${t.telefono ?? "-"}', style: const TextStyle(fontSize: 11)),
                      trailing: ElevatedButton(
                        onPressed: () => _toggleVerificado(t),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Validar', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, String sub, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(value, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: color)),
            Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }

  // ─── TAB 1: Validar Técnicos ─────────────────────────────────────────
  Widget _buildValidarTecnicosTab() {
    if (_isLoading) return const SkeletonList(itemCount: 4);
    return RefreshIndicator(
      onRefresh: _cargarTodo,
      color: const Color(0xFF6366F1),
      child: _tecnicos.isEmpty
          ? const Center(child: Text('No hay técnicos registrados'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _tecnicos.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == _tecnicos.length) {
                  return PaginationBar(
                    currentPage: _viewModel.tecnicosPage,
                    hasNextPage: _viewModel.tecnicosHasNext,
                    isLoading: _isLoading,
                    onPrevious: _viewModel.tecnicosAnterior,
                    onNext: _viewModel.tecnicosSiguiente,
                  );
                }
                final t = _tecnicos[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  elevation: 1.5,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.12),
                      child: Text(
                        t.nombre.isNotEmpty ? t.nombre[0].toUpperCase() : 'T',
                        style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(t.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.dniVerificado ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            t.dniVerificado ? 'Verificado' : 'Pendiente',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: t.dniVerificado ? const Color(0xFF059669) : const Color(0xFFD97706),
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Doc: ${t.tipoDocumento ?? "DNI"} - ${t.numeroDocumento ?? "No especificado"}', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                        Text('📞 ${t.telefono ?? "-"} • ✉️ ${t.correo ?? "-"}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _toggleVerificado(t),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: t.dniVerificado ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(t.dniVerificado ? 'Revocar' : 'Validar', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // ─── TAB 2: Categorías ──────────────────────────────────────────────
  Widget _buildCategoriasTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: _crearCategoriaModal,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Nueva Categoría'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _cargarTodo,
            color: const Color(0xFF6366F1),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _viewModel.categoriasPaginadas.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == _viewModel.categoriasPaginadas.length) {
                  return PaginationBar(
                    currentPage: _viewModel.categoriasPage,
                    hasNextPage: _viewModel.categoriasHasNext,
                    totalPages: _viewModel.categoriasTotalPages,
                    isLoading: _isLoading,
                    onPrevious: _viewModel.categoriasAnterior,
                    onNext: _viewModel.categoriasSiguiente,
                  );
                }
                final cat = _viewModel.categoriasPaginadas[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  elevation: 1.5,
                  child: ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Text(cat.icono ?? '🛠️', style: const TextStyle(fontSize: 22))),
                    ),
                    title: Text(cat.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('slug: ${cat.slug ?? "-"}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    trailing: Switch(
                      value: cat.activo,
                      activeThumbColor: const Color(0xFF10B981),
                      onChanged: (val) => _toggleCategoria(cat),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // ─── TAB 3: Historial Solicitudes ───────────────────────────────────
  Widget _buildSolicitudesTab() {
    if (_isLoading) return const SkeletonList(itemCount: 4);
    return RefreshIndicator(
      onRefresh: _cargarTodo,
      color: const Color(0xFF6366F1),
      child: _solicitudes.isEmpty
          ? const Center(child: Text('No hay solicitudes registradas'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _solicitudes.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == _solicitudes.length) {
                  return PaginationBar(
                    currentPage: _viewModel.solicitudesPage,
                    hasNextPage: _viewModel.solicitudesHasNext,
                    isLoading: _isLoading,
                    onPrevious: _viewModel.solicitudesAnterior,
                    onNext: _viewModel.solicitudesSiguiente,
                  );
                }
                final sol = _solicitudes[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  elevation: 1.5,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(sol.nombreCategoria, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                            StatusBadge(status: sol.estado),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(sol.descripcion, style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text('👤 Cliente: ${sol.nombreCliente ?? "Cliente"}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            const Spacer(),
                            Text('📍 ${sol.distrito}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          ],
                        ),
                        if (sol.precioPactado != null) ...[
                          const SizedBox(height: 4),
                          Text('💵 Pactado: S/ ${sol.precioPactado!.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF059669))),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
