import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/subscription_record.dart';

class SubscriptionService {
  SubscriptionService({SupabaseClient? cliente})
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  Stream<List<Map<String, dynamic>>> escucharSuscripcion({
    required String usuarioId,
    required int partidoId,
  }) {
    final controlador =
        StreamController<List<Map<String, dynamic>>>.broadcast();

    _obtenerSuscripcion(usuarioId: usuarioId, partidoId: partidoId).then((
      suscripcion,
    ) {
      if (!controlador.isClosed) {
        controlador.add(<Map<String, dynamic>>[
          if (suscripcion != null) _aMapaSuscripcion(suscripcion),
        ]);
      }
    }, onError: controlador.addError);

    _cliente
        .channel('suscripciones:$usuarioId:$partidoId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'suscripciones',
          callback: (payload) async {
            try {
              final suscripcion = await _obtenerSuscripcion(
                usuarioId: usuarioId,
                partidoId: partidoId,
              );

              if (!controlador.isClosed) {
                controlador.add(<Map<String, dynamic>>[
                  if (suscripcion != null) _aMapaSuscripcion(suscripcion),
                ]);
              }
            } catch (error) {
              if (!controlador.isClosed) {
                controlador.addError(error);
              }
            }
          },
        )
        .subscribe();

    return controlador.stream;
  }

  Future<SubscriptionRecord?> obtenerSuscripcion({
    required String usuarioId,
    required int partidoId,
  }) async {
    return _obtenerSuscripcion(usuarioId: usuarioId, partidoId: partidoId);
  }

  Future<SubscriptionRecord?> _obtenerSuscripcion({
    required String usuarioId,
    required int partidoId,
  }) async {
    final Map<String, dynamic>? datos = await _cliente
        .from('suscripciones')
        .select()
        .eq('usuario_id', usuarioId)
        .eq('partido_id', partidoId)
        .limit(1)
        .maybeSingle();

    if (datos == null) {
      return null;
    }

    return SubscriptionRecord.fromMap(datos);
  }

  Map<String, dynamic> _aMapaSuscripcion(SubscriptionRecord suscripcion) {
    return <String, dynamic>{
      'id': suscripcion.id,
      'usuario_id': suscripcion.usuarioId,
      'partido_id': suscripcion.partidoId,
      'estado': suscripcion.estado,
      'referencia_pago': suscripcion.referenciaPago,
      'url_comprobante': suscripcion.urlComprobante,
      'fecha_creacion': suscripcion.creadoEn.toIso8601String(),
    };
  }

  Future<void> crearSuscripcionPendiente({
    required String usuarioId,
    required int partidoId,
    required String referenciaPago,
    required String urlComprobante,
  }) async {
    await _cliente.from('suscripciones').insert(<String, dynamic>{
      'usuario_id': usuarioId,
      'partido_id': partidoId,
      'estado': 'pendiente',
      'referencia_pago': referenciaPago.trim(),
      'url_comprobante': urlComprobante,
    });
  }
}
