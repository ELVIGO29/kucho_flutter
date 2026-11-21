import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../cliente/cliente_home_screen.dart';
import '../tecnico/tecnico_dashboard_screen.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _correoController = TextEditingController();
  final _dniController = TextEditingController();
  final _distritoController = TextEditingController();
  final _biografiaController = TextEditingController();

  String _rol = 'CLIENTE';
  String _tipoDocumento = 'DNI';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _aceptoPoliticas = false;

  static const _tiposDocumento = ['DNI', 'CE', 'PASAPORTE', 'RUC'];

  static const _distritosPopulares = [
    'Trujillo',
    'Víctor Larco Herrera',
    'Huanchaco',
    'La Esperanza',
    'El Porvenir',
    'Florencia de Mora',
    'Moche',
    'Salaverry',
    'Laredo',
  ];

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_aceptoPoliticas) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes aceptar los términos y condiciones'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final res = await ApiService.registro(
        nombre: _nombreController.text.trim(),
        telefono: _telefonoController.text.trim(),
        contrasena: _passwordController.text.trim(),
        rol: _rol,
        tipoDocumento: _tipoDocumento,
        correo: _correoController.text.trim().isEmpty
            ? null
            : _correoController.text.trim(),
        distrito: _distritoController.text.trim().isEmpty
            ? null
            : _distritoController.text.trim(),
        numeroDocumento: _dniController.text.trim().isEmpty
            ? null
            : _dniController.text.trim(),
        biografia: _rol == 'TECNICO' && _biografiaController.text.trim().isNotEmpty
            ? _biografiaController.text.trim()
            : null,
      );

      await SessionService.guardarSesion(
        token: res.token,
        id: res.idUsuario,
        email: _correoController.text.trim().isEmpty
            ? '${_telefonoController.text.trim()}@kucho.pe'
            : _correoController.text.trim(),
        nombre: res.nombre ?? _nombreController.text.trim(),
        rol: res.rol,
      );

      if (!mounted) return;

      Widget target = (res.rol == 'TECNICO')
          ? const TecnicoDashboardScreen()
          : const ClienteHomeScreen();

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => target),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esTecnico = _rol == 'TECNICO';
    final colorPrimario = esTecnico ? const Color(0xFF4F46E5) : const Color(0xFFFF6F00);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: esTecnico
                            ? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)]
                            : [const Color(0xFFFF6F00), const Color(0xFFEA580C)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        esTecnico ? '👷' : '👤',
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    esTecnico ? 'Registro de Técnico' : 'Registro de Cliente',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const Center(
                  child: Text(
                    'Únete a la comunidad Kucho en Trujillo',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Selector de Rol ──
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      _buildRolTab('CLIENTE', '👤', 'Soy Cliente', const Color(0xFFFF6F00)),
                      _buildRolTab('TECNICO', '🔧', 'Soy Técnico', const Color(0xFF4F46E5)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Formulario en Card ──
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nombre Completo *
                      _buildLabel('Nombre Completo', required: true),
                      TextFormField(
                        controller: _nombreController,
                        decoration: _inputDecoration(
                          hint: 'Ej. Juan Pérez Rodríguez',
                          icon: Icons.person_outline,
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'El nombre es obligatorio';
                          if (v.trim().length < 3) return 'Mínimo 3 caracteres';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Teléfono *
                      _buildLabel('Número de Celular', required: true),
                      TextFormField(
                        controller: _telefonoController,
                        keyboardType: TextInputType.phone,
                        maxLength: 9,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: _inputDecoration(
                          hint: '987 654 321',
                          icon: Icons.phone_outlined,
                          prefix: '🇵🇪 +51  ',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'El teléfono es obligatorio';
                          if (v.trim().length != 9) return 'Debe tener 9 dígitos';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Tipo y Número de Documento
                      _buildLabel('Documento de Identidad', required: false),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tipo Documento
                          SizedBox(
                            width: 120,
                            child: DropdownButtonFormField<String>(
                              initialValue: _tipoDocumento,
                              isExpanded: true,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                              ),
                              items: _tiposDocumento
                                  .map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13))))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _tipoDocumento = val);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Número Documento
                          Expanded(
                            child: TextFormField(
                              controller: _dniController,
                              keyboardType: TextInputType.text,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                              ],
                              decoration: _inputDecoration(
                                hint: _tipoDocumento == 'DNI' ? '12345678' : 'Número',
                                icon: Icons.badge_outlined,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Distrito
                      _buildLabel('Distrito', required: false),
                      Autocomplete<String>(
                        optionsBuilder: (textEditingValue) {
                          if (textEditingValue.text.isEmpty) return _distritosPopulares;
                          return _distritosPopulares.where(
                            (d) => d.toLowerCase().contains(textEditingValue.text.toLowerCase()),
                          );
                        },
                        fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                          _distritoController.text = controller.text;
                          return TextFormField(
                            controller: controller,
                            focusNode: focusNode,
                            decoration: _inputDecoration(
                              hint: 'Ej. Trujillo, La Esperanza...',
                              icon: Icons.location_on_outlined,
                            ),
                            onChanged: (v) => _distritoController.text = v,
                          );
                        },
                        onSelected: (val) => _distritoController.text = val,
                      ),
                      const SizedBox(height: 16),

                      // Correo Electrónico
                      _buildLabel('Correo Electrónico', required: false, optional: true),
                      TextFormField(
                        controller: _correoController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDecoration(
                          hint: 'correo@ejemplo.com',
                          icon: Icons.email_outlined,
                        ),
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                              return 'Formato de correo inválido';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Biografía (solo técnicos)
                      if (esTecnico) ...[
                        _buildLabel('Biografía / Especialidad', required: false),
                        TextFormField(
                          controller: _biografiaController,
                          maxLines: 3,
                          decoration: _inputDecoration(
                            hint: 'Cuéntanos sobre tu experiencia y trabajos técnicos...',
                            icon: Icons.work_history_outlined,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Contraseña *
                      _buildLabel('Contraseña', required: true),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: _inputDecoration(
                          hint: 'Mínimo 6 caracteres',
                          icon: Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: const Color(0xFF94A3B8),
                              size: 20,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'La contraseña es obligatoria';
                          if (v.trim().length < 6) return 'Mínimo 6 caracteres';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Aceptar términos ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _aceptoPoliticas,
                        onChanged: (v) => setState(() => _aceptoPoliticas = v ?? false),
                        activeColor: colorPrimario,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _aceptoPoliticas = !_aceptoPoliticas),
                        child: const Text(
                          'Acepto los Términos y Condiciones de uso y la Política de Privacidad de Kucho',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Botón Registrar ──
                ElevatedButton(
                  onPressed: _isLoading ? null : _registrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorPrimario,
                    disabledBackgroundColor: colorPrimario.withValues(alpha: 0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          esTecnico ? 'Registrarme como Técnico' : 'Crear Cuenta de Cliente',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 16),

                // ── Link a login ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿Ya tienes una cuenta? ', style: TextStyle(color: Color(0xFF64748B))),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        'Inicia sesión',
                        style: TextStyle(color: colorPrimario, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ──

  Widget _buildRolTab(String rol, String emoji, String label, Color color) {
    final selected = _rol == rol;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _rol = rol),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 2))]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: selected ? color : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false, bool optional = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155)),
          ),
          if (required)
            const Text(' *', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 13)),
          if (optional)
            const Text(' (opcional)', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, required IconData icon, String? prefix}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
      prefixText: prefix,
      prefixStyle: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
      counterText: '',
    );
  }
}
