class SubscriptionRecord {
  const SubscriptionRecord({
    required this.id,
    required this.usuarioId,
    required this.partidoId,
    required this.estado,
    this.referenciaPago,
    this.urlComprobante,
    required this.creadoEn,
  });

  factory SubscriptionRecord.fromMap(Map<String, dynamic> datos) {
    return SubscriptionRecord(
      id: _aTexto(datos['id']),
      usuarioId: datos['usuario_id'] as String,
      partidoId: _aEntero(datos['partido_id']),
      estado: datos['estado'] as String,
      referenciaPago: datos['referencia_pago'] as String?,
      urlComprobante: datos['url_comprobante'] as String?,
      creadoEn: DateTime.parse(datos['fecha_creacion'] as String),
    );
  }

  static String _aTexto(dynamic valor) {
    if (valor is num) {
      return valor.toString();
    }

    return valor?.toString() ?? '';
  }

  static int _aEntero(dynamic valor) {
    if (valor is num) {
      return valor.toInt();
    }

    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }

  final String id;
  final String usuarioId;
  final int partidoId;
  final String estado;
  final String? referenciaPago;
  final String? urlComprobante;
  final DateTime creadoEn;

  bool get estaPendiente => estado == 'pendiente';
  bool get estaAprobado => estado == 'aprobado';
  bool get estaRechazado => estado == 'rechazado';
}
