import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/mock_matches.dart';
import '../../models/match_event.dart';
import '../../services/partido_service.dart';
import '../payment/payment_screen.dart';

class PaymentRouteScreen extends StatefulWidget {
  const PaymentRouteScreen({super.key, required this.matchId});

  final String matchId;

  @override
  State<PaymentRouteScreen> createState() => _PaymentRouteScreenState();
}

class _PaymentRouteScreenState extends State<PaymentRouteScreen> {
  final PartidoService _partidoService = PartidoService();
  MatchEvent? _partido;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarPartido();
  }

  Future<void> _cargarPartido() async {
    final int? idSupabase = int.tryParse(widget.matchId);

    MatchEvent? partido;

    if (idSupabase != null) {
      partido = await _partidoService.obtenerPartidoPublicoPorId(idSupabase);
    }

    partido ??= findMatchById(widget.matchId);

    if (!mounted) return;

    setState(() {
      _partido = partido;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final MatchEvent? partido = _partido;

    if (partido == null) {
      return _PartidoNoEncontrado(matchId: widget.matchId);
    }

    return PaymentScreen(partido: partido);
  }
}

class _PartidoNoEncontrado extends StatelessWidget {
  const _PartidoNoEncontrado({required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('No encontrado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.payment_rounded,
                size: 64,
                color: AppColors.orange,
              ),
              const SizedBox(height: 24),
              const Text(
                'No se pudo abrir el pago para este partido.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                'ID recibido: $matchId',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
