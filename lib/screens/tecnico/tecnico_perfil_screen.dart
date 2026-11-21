import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../../models/models.dart';
import '../auth/login_screen.dart';

class TecnicoPerfilScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TecnicoPerfilScreen({super.key, this.onBack});

  @override
  State<TecnicoPerfilScreen> createState() => _TecnicoPerfilScreenState();
}

class _TecnicoPerfilScreenState extends State<TecnicoPerfilScreen> {
  TecnicoPerfil? _perfil;
  bool _isLoading = true;
  bool _isSavingPerfil = false;
  bool _isSavingDoc = false;

  final TextEditingController _bioCtrl = TextEditingController();
  final TextEditingController _zonasCtrl = TextEditingController();
  final TextEditingController _numDocCtrl = TextEditingController();
  String _tipoDoc = 'DNI';
  final List<String> _tiposDoc = ['DNI', 'CE', 'PASAPORTE'];

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  @override
  void dispose() {
    _bioCtrl.dispose();
    _zonasCtrl.dispose();
    _numDocCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarPerfil() async {
    setState(() => _isLoading = true);
    try {
      final p = await ApiService.obtenerPerfilTecnico();
      if (mounted) {
        setState(() {
          _perfil = p;
          _bioCtrl.text = p.biografia ?? '';
          _zonasCtrl.text = p.zonas.join(', ');
          _numDocCtrl.text = p.numeroDocumento ?? '';
          if (p.tipoDocumento != null && _tiposDoc.contains(p.tipoDocumento)) {
            _tipoDoc = p.tipoDocumento!;
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _guardarInfoProfesional() async {
    setState(() => _isSavingPerfil = true);
    try {
      final zonasList = _zonasCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final updated = await ApiService.actualizarPerfilTecnico(
        biografia: _bioCtrl.text.trim(),
        zonas: zonasList,
      );

      if (mounted) {
        setState(() {
          _perfil = updated;
          _isSavingPerfil = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Información profesional guardada'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSavingPerfil = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _guardarDocumento() async {
    if (_numDocCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa el número de documento'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSavingDoc = true);
    try {
      final updated = await ApiService.registrarDocumentoTecnico(
        tipoDocumento: _tipoDoc,
        numeroDocumento: _numDocCtrl.text.trim(),
      );

      if (mounted) {
        setState(() {
          _perfil = updated;
          _isSavingDoc = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Documento registrado para validación'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSavingDoc = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _cerrarSesion() async {
    await SessionService.cerrarSesion();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Mi Perfil',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF0F172A)),
                onPressed: widget.onBack,
              )
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : RefreshIndicator(
              onRefresh: _cargarPerfil,
              color: const Color(0xFF6366F1),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header con Avatar y Verificación
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      color: Colors.white,
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  (_perfil?.nombre ?? 'T').take(1).toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _perfil?.nombre ?? 'Técnico',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: (_perfil?.dniVerificado == true)
                                    ? const Color(0xFFD1FAE5)
                                    : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                (_perfil?.dniVerificado == true)
                                    ? '✅ Identidad Verificada'
                                    : '⚠️ Identidad No Verificada',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: (_perfil?.dniVerificado == true)
                                      ? const Color(0xFF059669)
                                      : const Color(0xFFD97706),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Datos Personales (Lectura)
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      color: Colors.white,
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Datos Personales',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow('NOMBRE COMPLETO', _perfil?.nombre ?? '-'),
                            const SizedBox(height: 12),
                            _buildInfoRow('CORREO ELECTRÓNICO', _perfil?.correo ?? '-'),
                            const SizedBox(height: 12),
                            _buildInfoRow('TELÉFONO', _perfil?.telefono ?? '-'),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'DOCUMENTO',
                              '${_perfil?.tipoDocumento ?? "DNI"} - ${_perfil?.numeroDocumento ?? "No registrado"}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Información Profesional
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      color: Colors.white,
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Información Profesional',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _bioCtrl,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Biografía / Presentación',
                                hintText: 'Cuéntale a tus clientes tu experiencia y especialidades...',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _zonasCtrl,
                              decoration: InputDecoration(
                                labelText: 'Zonas de cobertura (separadas por coma)',
                                hintText: 'Ej. Trujillo, Victor Larco, Huanchaco',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isSavingPerfil ? null : _guardarInfoProfesional,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6366F1),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: _isSavingPerfil
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : const Text('Guardar Información', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Registro / Actualización de Documento
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      color: Colors.white,
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Documento de Identidad',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Requerido para verificar tu perfil y habilitar la postulación a servicios.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String>(
                              initialValue: _tipoDoc,
                              items: _tiposDoc.map((tipo) {
                                return DropdownMenuItem(value: tipo, child: Text(tipo));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _tipoDoc = val);
                              },
                              decoration: InputDecoration(
                                labelText: 'Tipo de documento',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _numDocCtrl,
                              decoration: InputDecoration(
                                labelText: 'Número de documento',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isSavingDoc ? null : _guardarDocumento,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: _isSavingDoc
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : const Text('Registrar Documento', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Cerrar Sesión
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _cerrarSesion,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE11D48),
                          side: const BorderSide(color: Color(0xFFE11D48), width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Cerrar Sesión', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 0.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
        ),
      ],
    );
  }
}

extension _StringExt on String {
  String take(int n) => length <= n ? this : substring(0, n);
}
