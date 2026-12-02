import 'package:flutter/material.dart';
import '../../viewmodels/login_viewmodel.dart';
import '../cliente/cliente_home_screen.dart';
import '../tecnico/tecnico_dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;
  final _telefonoController = TextEditingController(text: '999888777');
  final _otpController = TextEditingController(text: '123456');

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel();
  }

  @override
  void dispose() {
    _telefonoController.dispose();
    _otpController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _solicitarCodigo() async {
    final ok = await _viewModel.solicitarCodigo(_telefonoController.text);
    if (!mounted) return;

    if (ok) {
      _otpController.text = '123456';
      if (_viewModel.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_viewModel.successMessage!),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage!),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  Future<void> _verificarCodigo() async {
    final auth = await _viewModel.verificarCodigo(
      telefonoRaw: _telefonoController.text,
      codigo: _otpController.text,
    );

    if (!mounted) return;

    if (auth != null) {
      final rolUpper = auth.rol.toUpperCase();
      Widget homeScreen;
      if (rolUpper == 'ADMIN') {
        homeScreen = const AdminDashboardScreen();
      } else if (rolUpper == 'TECNICO') {
        homeScreen = const TecnicoDashboardScreen();
      } else {
        homeScreen = const ClienteHomeScreen();
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => homeScreen),
        (route) => false,
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage!),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  void _seleccionarRolPrueba(String telefono) {
    _telefonoController.text = telefono;
    _otpController.text = '123456';
    _viewModel.volverAPasoTelefono();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo con Gradiente
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'K',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Kucho',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Text(
                      'Servicios técnicos para el hogar',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Tarjeta Principal de Login
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _viewModel.pasoOtpEnviado
                            ? _buildPasoVerificar()
                            : _buildPasoTelefono(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Selector Rápido de Roles de Prueba
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Acceso rápido para demostración:',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _buildRolChip('Cliente', '999888777', const Color(0xFF6366F1)),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _buildRolChip('Técnico', '987654321', const Color(0xFF10B981)),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _buildRolChip('Admin', '999999999', const Color(0xFFF59E0B)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Enlace a Registro
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '¿No tienes una cuenta? ',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const RegistroScreen()),
                            );
                          },
                          child: const Text(
                            'Regístrate aquí',
                            style: TextStyle(
                              color: Color(0xFF6366F1),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRolChip(String rol, String telefono, Color color) {
    final seleccionado = _telefonoController.text == telefono;
    return InkWell(
      onTap: () => _seleccionarRolPrueba(telefono),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: seleccionado ? color.withValues(alpha: 0.12) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: seleccionado ? color : const Color(0xFFE2E8F0),
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Text(
          rol,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: seleccionado ? FontWeight.bold : FontWeight.w500,
            color: seleccionado ? color : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildPasoTelefono() {
    return Column(
      key: const ValueKey('pasoTelefono'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Ingresa tu teléfono',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ingresa tu número celular registrado',
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _telefonoController,
          keyboardType: TextInputType.phone,
          maxLength: 9,
          decoration: InputDecoration(
            counterText: '',
            prefixText: '+51 ',
            prefixStyle: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            hintText: 'Número de teléfono',
            prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF6366F1)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _viewModel.isLoading ? null : _solicitarCodigo,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: _viewModel.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Enviar código', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        const SizedBox(height: 14),
        const Text(
          'Te enviaremos un código de verificación (OTP) por SMS',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }

  Widget _buildPasoVerificar() {
    final tel = _viewModel.limpiarTelefono(_telefonoController.text);
    return Column(
      key: const ValueKey('pasoVerificar'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Verificar Código',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        Text(
          'Enviado al +51 $tel',
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8, color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            hintStyle: TextStyle(letterSpacing: 8, color: Colors.grey.shade400),
            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF6366F1)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _viewModel.isLoading ? null : _verificarCodigo,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: _viewModel.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Ingresar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _viewModel.isLoading
              ? null
              : () {
                  _viewModel.volverAPasoTelefono();
                },
          child: const Text(
            '← Cambiar número de teléfono',
            style: TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
