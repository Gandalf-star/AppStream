import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/mock_matches.dart';
import '../models/match_event.dart';

class PartidoService {
  PartidoService({SupabaseClient? cliente})
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  Future<List<MatchEvent>> obtenerPartidosPublicos() async {
    try {
      final List<Map<String, dynamic>> datos = await _cliente
          .from('partidos_publicos')
          .select()
          .order('fecha_inicio', ascending: true);

      final List<MatchEvent> partidos = datos.map(_partidoDesdeMapa).toList();

      if (partidos.isEmpty) {
        return mockMatches;
      }

      return partidos;
    } catch (_) {
      return mockMatches;
    }
  }

  Future<MatchEvent?> obtenerPartidoPublicoPorId(int id) async {
    try {
      final Map<String, dynamic>? datos = await _cliente
          .from('partidos_publicos')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (datos == null) {
        return null;
      }

      return _partidoDesdeMapa(datos);
    } catch (_) {
      return null;
    }
  }

  MatchEvent _partidoDesdeMapa(Map<String, dynamic> datos) {
    final int id = (datos['id'] as num).toInt();
    final DateTime fechaInicio = DateTime.parse(
      datos['fecha_inicio'] as String,
    );

    return MatchEvent(
      id: id.toString(),
      databaseId: id,
      title: datos['titulo'] as String,
      localTeam: datos['equipo_local'] as String,
      visitorTeam: datos['equipo_visitante'] as String,
      dateLabel: _fechaRelativa(fechaInicio),
      timeLabel: _hora(fechaInicio),
      competition: 'CojedesLive',
      status: _esEnVivo(fechaInicio) ? MatchStatus.live : MatchStatus.upcoming,
      venue: 'Transmisión online',
      price: '\$5.00',
      youtubeUrl: '',
    );
  }

  String _fechaRelativa(DateTime fecha) {
    final DateTime ahora = DateTime.now();
    final DateTime hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final DateTime diaEvento = DateTime(fecha.year, fecha.month, fecha.day);
    final int diferenciaDias = diaEvento.difference(hoy).inDays;

    if (diferenciaDias == 0) {
      return 'Hoy';
    }

    if (diferenciaDias == 1) {
      return 'Mañana';
    }

    return _nombreDia(fecha);
  }

  String _nombreDia(DateTime fecha) {
    const List<String> dias = <String>[
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];

    return dias[fecha.weekday - 1];
  }

  String _hora(DateTime fecha) {
    final String hora = fecha.hour.toString().padLeft(2, '0');
    final String minuto = fecha.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  bool _esEnVivo(DateTime fecha) {
    return DateTime.now().isAfter(fecha.subtract(const Duration(minutes: 5))) &&
        DateTime.now().isBefore(fecha.add(const Duration(hours: 3)));
  }
}
