import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../viewmodels/billetera_viewmodel.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/skeleton_card.dart';

class BilleteraChartPainter extends CustomPainter {
  final List<double> montos;

  BilleteraChartPainter(this.montos);

  @override
  void paint(Canvas canvas, Size size) {
    if (montos.isEmpty) return;

    final paintLine = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final paintFill = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.35),
          const Color(0xFF10B981).withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final maxVal = montos.reduce((a, b) => a > b ? a : b);
    final minVal = montos.reduce((a, b) => a < b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (montos.length - 1 == 0 ? 1 : montos.length - 1);

    for (int i = 0; i < montos.length; i++) {
      final x = i * stepX;
      final normalized = (montos[i] - minVal) / range;
      final y = size.height - (normalized * (size.height - 30) + 15);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = const Color(0xFF10B981));
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant BilleteraChartPainter oldDelegate) => true;
}

class BilleteraScreen extends StatefulWidget {
  const BilleteraScreen({super.key});

  @override
  State<BilleteraScreen> createState() => _BilleteraScreenState();
}

class _BilleteraScreenState extends State<BilleteraScreen> {
  late final BilleteraViewModel _viewModel;
  final TextEditingController _montoCustomCtrl = TextEditingController();

  final List<double> _quickChips = [10.0, 20.0, 50.0, 100.0];

  @override
  void initState() {
    super.initState();
    _viewModel = BilleteraViewModel();
    _viewModel.cargarBilletera();
  }

  @override
  void dispose() {
    _montoCustomCtrl.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _cargarBilletera() async {
    await _viewModel.cargarBilletera();
  }

  Future<void> _recargarSaldo(double monto) async {
    if (monto <= 0) return;

    final ok = await _viewModel.recargarSaldo(monto);
    if (!mounted) return;
    if (ok) {
      _montoCustomCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Recarga de S/ ${monto.toStringAsFixed(2)} exitosa'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${_viewModel.errorMessage}'), backgroundColor: Colors.red),
      );
    }
  }

  Billetera? get _billetera => _viewModel.billetera;
  bool get _isLoading => _viewModel.isLoading;
  bool get _isRecargando => _viewModel.isRecargando;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final saldo = _billetera?.saldoActual ?? 0.0;
    final transacciones = _billetera?.transacciones ?? [];
    final montos = transacciones.map((t) => t.monto).toList();
    if (montos.isEmpty) montos.addAll([0, saldo * 0.5, saldo]);

    // Semáforo de salud de saldo
    String semaforoTexto;
    Color semaforoFondo;
    Color semaforoBorde;
    Color semaforoTextoColor;

    if (saldo >= 30.0) {
      semaforoTexto = '🟢 Saldo Óptimo: Estás listo para postular a cualquier servicio.';
      semaforoFondo = const Color(0xFFECFDF5);
      semaforoBorde = const Color(0xFFA7F3D0);
      semaforoTextoColor = const Color(0xFF065F46);
    } else if (saldo >= 10.0) {
      semaforoTexto = '🟡 Saldo Moderado: Te recomendamos recargar para no perder oportunidades.';
      semaforoFondo = const Color(0xFFFFFBEB);
      semaforoBorde = const Color(0xFFFDE68A);
      semaforoTextoColor = const Color(0xFF92400E);
    } else {
      semaforoTexto = '🔴 Saldo Crítico: No podrás postular a servicios de mayor valor.';
      semaforoFondo = const Color(0xFFFEF2F2);
      semaforoBorde = const Color(0xFFFECACA);
      semaforoTextoColor = const Color(0xFF991B1B);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text(
          'Mi Billetera Pro',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const SkeletonList(itemCount: 3)
          : RefreshIndicator(
              onRefresh: _cargarBilletera,
              color: const Color(0xFF6366F1),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tarjeta Principal de Saldo (Estilo Kotlin Pro)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Saldo disponible',
                                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Comisión fija 12%',
                                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'S/ ${saldo.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Ganancias acumuladas y saldo para retención de comisión',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Semáforo de Saldo
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: semaforoFondo,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: semaforoBorde),
                      ),
                      child: Text(
                        semaforoTexto,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: semaforoTextoColor),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Recarga Rápida (Chips + S/ 10, + S/ 20, + S/ 50, + S/ 100)
                    const Text(
                      'Recarga Rápida de Saldo',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _quickChips.map((monto) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ElevatedButton(
                              onPressed: _isRecargando ? null : () => _recargarSaldo(monto),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF6366F1),
                                elevation: 1.5,
                                side: const BorderSide(color: Color(0xFFC7D2FE)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                '+ S/ ${monto.toInt()}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Recarga Manual Personalizada
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      color: Colors.white,
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Recarga Manual de Saldo',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _montoCustomCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: 'Otro monto en Soles (S/)',
                                hintText: 'Ej. 35.00',
                                prefixText: 'S/ ',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isRecargando
                                    ? null
                                    : () {
                                        final monto = double.tryParse(_montoCustomCtrl.text.trim());
                                        if (monto == null || monto <= 0) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Ingresa un monto válido mayor a 0')),
                                          );
                                          return;
                                        }
                                        _recargarSaldo(monto);
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6366F1),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: _isRecargando
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : const Text('Recargar Saldo', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Gráfico de Evolución de Ingresos
                    const Text(
                      'Evolución de Ingresos',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 140,
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: CustomPaint(
                        painter: BilleteraChartPainter(montos),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Historial de Movimientos
                    const Text(
                      'Historial de Movimientos',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 10),
                    if (transacciones.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(28),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Center(
                          child: Text(
                            'No hay transacciones registradas aún.',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                          ),
                        ),
                      )
                    else ...[
                      ..._viewModel.transaccionesPaginadas.map((t) => _buildTransaccionTile(t)),
                      if (_viewModel.totalPages > 1)
                        PaginationBar(
                          currentPage: _viewModel.currentPage,
                          hasNextPage: _viewModel.hasNextPage,
                          totalPages: _viewModel.totalPages,
                          isLoading: _isLoading,
                          onPrevious: _viewModel.paginaAnterior,
                          onNext: _viewModel.paginaSiguiente,
                        ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
      },
    );
  }

  Widget _buildTransaccionTile(TransaccionBilletera t) {
    // RECARGA o INGRESO son movimientos positivos en la billetera
    final tipoUpper = t.tipo.toUpperCase();
    final esIngreso = tipoUpper == 'RECARGA' || tipoUpper == 'INGRESO';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: esIngreso ? const Color(0xFFDCFCE7) : const Color(0xFFFFE4E6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            esIngreso ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            color: esIngreso ? const Color(0xFF166534) : const Color(0xFFBE123C),
            size: 22,
          ),
        ),
        title: Text(
          t.descripcion ?? (esIngreso ? 'Recarga de saldo ficticio' : 'Comisión de plataforma (12%)'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
        ),
        subtitle: Text(
          t.fecha.length >= 19 ? t.fecha.substring(0, 19).replaceAll('T', ' ') : t.fecha,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        trailing: Text(
          '${esIngreso ? '+' : '-'} S/ ${t.monto.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            color: esIngreso ? const Color(0xFF166534) : const Color(0xFFBE123C),
          ),
        ),
      ),
    );
  }
}
