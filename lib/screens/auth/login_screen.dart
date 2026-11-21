import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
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
  final _telefonoController = TextEditingController(text: '999888777');
  final _otpController = TextEditingController(text: '123456');
  bool _isLoading = false;
  bool _pasoOtpEnviado = false;

  @override
  void dispose() {
    _telefonoController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String _limpiarTelefono(String raw) {
    return raw.replaceAll('+51', '').replaceAll(' ', '').trim();
  }

  Future<void> _solicitarCodigo() async {
    final tel = _limpiarTelefono(_telefonoController.text);
    if (tel.isEmpty || tel.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un número de teléfono válido (9 dígitos)'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ApiService.solicitarOtp(tel);
      if (!mounted) return;
      setState(() {
        _pasoOtpEnviado = true;
        _otpController.text = '123456';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Código SMS enviado al +51 $tel'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      // Fallback para pruebas con código maestro 123456
      setState(() {
        _pasoOtpEnviado = true;
        _otpController.text = '123456';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código SMS generado (Usa 123456 para pruebas)'),
          backgroundColor: Color(0xFF6366F1),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verificarCodigo() async {
    final tel = _limpiarTelefono(_telefonoController.text);
    final codigo = _otpController.text.trim();

    if (codigo.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El código debe tener 6 dígitos'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = await ApiService.verificarOtp(
        telefono: tel,
        codigo: codigo,
      );

      await SessionService.guardarSesion(
        token: auth.token,
        id: auth.idUsuario,
        email: '',
        nombre: auth.nombre ?? 'Usuario',
        rol: auth.rol,
      );

      if (!mounted) return;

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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _seleccionarRolPrueba(String telefono) {
    setState(() {
      _telefonoController.text = telefono;
      _pasoOtpEnviado = false;
      _otpController.text = '123456';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo con Gradiente como Kotlin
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
                    child: Text('🔧', style: TextStyle(fontSize: 34)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kucho',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Inicia sesión en tu cuenta',
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 28),

                // Card Contenedor
                Card(
                  elevation: 4,
                  shadowColor: Colors.black.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _pasoOtpEnviado ? _buildPasoVerificar() : _buildPasoSolicitar(),
                  ),
                ),

                const SizedBox(height: 20),

                // Accesos Rápidos de Roles para Pruebas
                const Text(
                  'Accesos Rápidos:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTestChip('👤 Cliente', '999888777'),
                    const SizedBox(width: 8),
                    _buildTestChip('🔨 Técnico', '999222333'),
                    const SizedBox(width: 8),
                    _buildTestChip('🛡️ Admin', '999999999'),
                  ],
                ),

                const SizedBox(height: 24),

                // Registro
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿No tienes cuenta? ', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RegistroScreen()),
                        );
                      },
                      child: const Text(
                        'Regístrate',
                        style: TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold, fontSize: 14),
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
  }

  Widget _buildTestChip(String label, String telefono) {
    final isSelected = _telefonoController.text == telefono;
    return GestureDetector(
      onTap: () => _seleccionarRolPrueba(telefono),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFEEF2FF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFC7D2FE)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF4F46E5),
          ),
        ),
      ),
    );
  }

  Widget _buildPasoSolicitar() {
    return Column(
      key: const ValueKey('pasoSolicitar'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Ingresar',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 16),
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
          onPressed: _isLoading ? null : _solicitarCodigo,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: _isLoading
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
    final tel = _limpiarTelefono(_telefonoController.text);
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
          onPressed: _isLoading ? null : _verificarCodigo,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Ingresar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isLoading
              ? null
              : () {
                  setState(() => _pasoOtpEnviado = false);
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
