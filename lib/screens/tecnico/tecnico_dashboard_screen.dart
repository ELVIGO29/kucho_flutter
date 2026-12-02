import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/tecnico_dashboard_viewmodel.dart';
import '../auth/login_screen.dart';
import 'bolsa_trabajos_screen.dart';
import 'mis_trabajos_screen.dart';
import 'billetera_screen.dart';
import 'tecnico_perfil_screen.dart';

class TecnicoDashboardScreen extends StatefulWidget {
  const TecnicoDashboardScreen({super.key});

  @override
  State<TecnicoDashboardScreen> createState() => _TecnicoDashboardScreenState();
}

class _TecnicoDashboardScreenState extends State<TecnicoDashboardScreen> {
  late final TecnicoDashboardViewModel _viewModel;
  int _currentIndex = 0;

  String get _nombreTecnico => _viewModel.nombreTecnico;
  TecnicoPerfil? get _perfil => _viewModel.perfil;

  @override
  void initState() {
    super.initState();
    _viewModel = TecnicoDashboardViewModel();
    _viewModel.addListener(_onVmChange);
    _cargarInfo();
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

  void _cargarInfo() async {
    await _viewModel.cargarInfo();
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

  void _navegarA(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final primerNombre = _nombreTecnico.split(' ').first;

    final screens = [
      _buildDashboardContent(primerNombre),
      BolsaTrabajosScreen(onIrBilletera: () => _navegarA(3)),
      const MisTrabajosScreen(),
      const BilleteraScreen(),
      TecnicoPerfilScreen(onBack: () => _navegarA(0)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: const Color(0xFF6366F1).withValues(alpha: 0.15),
        backgroundColor: Colors.white,
        elevation: 8,
        destinations: const [
          NavigationDestination(
            icon: Text('🏠', style: TextStyle(fontSize: 20)),
            selectedIcon: Text('🏠', style: TextStyle(fontSize: 22)),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Text('💼', style: TextStyle(fontSize: 20)),
            selectedIcon: Text('💼', style: TextStyle(fontSize: 22)),
            label: 'Bolsa',
          ),
          NavigationDestination(
            icon: Text('🔨', style: TextStyle(fontSize: 20)),
            selectedIcon: Text('🔨', style: TextStyle(fontSize: 22)),
            label: 'Trabajos',
          ),
          NavigationDestination(
            icon: Text('💳', style: TextStyle(fontSize: 20)),
            selectedIcon: Text('💳', style: TextStyle(fontSize: 22)),
            label: 'Billetera',
          ),
          NavigationDestination(
            icon: Text('👤', style: TextStyle(fontSize: 20)),
            selectedIcon: Text('👤', style: TextStyle(fontSize: 22)),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(String primerNombre) {
    final dniVerificado = _perfil?.dniVerificado == true;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con gradiente como Kotlin TecnicoDashboardScreen
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'TÉCNICO PROFESIONAL',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                      tooltip: 'Cerrar sesión',
                      onPressed: _cerrarSesion,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Hola, $primerNombre 👋',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Panel del Técnico • Kucho Servicios',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Banner de DNI si no está verificado
          if (!dniVerificado && _perfil != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Identidad no verificada',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF991B1B), fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Registra tu DNI en tu perfil para comenzar a postular.',
                            style: TextStyle(color: Color(0xFFDC2626), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _navegarA(4),
                      child: const Text('Completar', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFDC2626))),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Tarjetas de Acceso Rápido (2x2 Grid)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Acceso Rápido',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _buildDashCard(
                        emoji: '💼',
                        titulo: 'Bolsa de Trabajos',
                        subtitulo: 'Ver disponibles',
                        colorFondo: const Color(0xFFEEF2FF),
                        onTap: () => _navegarA(1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDashCard(
                        emoji: '🔨',
                        titulo: 'Mis Trabajos',
                        subtitulo: 'En progreso',
                        colorFondo: const Color(0xFFECFDF5),
                        onTap: () => _navegarA(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDashCard(
                        emoji: '💳',
                        titulo: 'Mi Billetera',
                        subtitulo: 'Saldo y recargas',
                        colorFondo: const Color(0xFFFFF7ED),
                        onTap: () => _navegarA(3),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDashCard(
                        emoji: '👤',
                        titulo: 'Mi Perfil',
                        subtitulo: 'Actualizar datos',
                        colorFondo: const Color(0xFFFDF4FF),
                        onTap: () => _navegarA(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDashCard({
    required String emoji,
    required String titulo,
    required String subtitulo,
    required Color colorFondo,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: Colors.white,
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colorFondo,
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(height: 12),
              Text(
                titulo,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 2),
              Text(
                subtitulo,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
