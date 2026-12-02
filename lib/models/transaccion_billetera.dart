class TransaccionBilletera {
  final String idTransaccion;
  final double monto;
  final String tipo;
  final String fecha;
  final String? descripcion;

  TransaccionBilletera({
    required this.idTransaccion,
    required this.monto,
    required this.tipo,
    required this.fecha,
    this.descripcion,
  });

  factory TransaccionBilletera.fromJson(Map<String, dynamic> json) {
    return TransaccionBilletera(
      idTransaccion: json['idTransaccion'] ?? '',
      monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
      tipo: json['tipo'] ?? 'RECARGA',
      fecha: json['fecha'] ?? '',
      descripcion: json['descripcion'],
    );
  }
}
