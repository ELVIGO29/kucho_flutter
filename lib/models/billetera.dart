import 'transaccion_billetera.dart';

class Billetera {
  final double saldoActual;
  final List<TransaccionBilletera> transacciones;

  Billetera({
    required this.saldoActual,
    required this.transacciones,
  });

  factory Billetera.fromJson(Map<String, dynamic> json) {
    final list = json['transacciones'] as List<dynamic>? ?? [];
    return Billetera(
      saldoActual: (json['saldoActual'] as num?)?.toDouble() ?? 0.0,
      transacciones: list.map((t) => TransaccionBilletera.fromJson(t)).toList(),
    );
  }
}
