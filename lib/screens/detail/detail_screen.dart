import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/claymorphism_button.dart';
import '../../models/match_event.dart';
import '../../models/subscription_record.dart';
import '../../services/subscription_service.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.partido});

  final MatchEvent partido;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final SubscriptionService _subscriptionService = SubscriptionService();

  YoutubePlayerController? _youtubeController;
  bool _cargandoVideo = false;
  String? _mensajeVideo;

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  Stream<List<Map<String, dynamic>>> _streamSuscripcion(String usuarioId) {
    return _subscriptionService.escucharSuscripcion(
      usuarioId: usuarioId,
      partidoId: widget.partido.databaseId,
    );
  }

  Future<void> _cargarVideoDesdePartido() async {
    if (_youtubeController != null || _cargandoVideo) {
      return;
    }

    setState(() {
      _cargandoVideo = true;
      _mensajeVideo = null;
    });

    try {
      final Map<String, dynamic>? datosPartido = await Supabase.instance.client
          .from('partidos')
          .select('enlace_youtube')
          .eq('id', widget.partido.databaseId)
          .maybeSingle();

      final String youtubeUrl =
          datosPartido?['enlace_youtube'] as String? ?? '';
      final String? videoId = YoutubePlayer.convertUrlToId(youtubeUrl);

      if (videoId == null || videoId.isEmpty) {
        setState(() {
          _mensajeVideo =
              'Este partido no tiene un enlace de YouTube registrado en Supabase.';
        });
        return;
      }

      setState(() {
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: false,
            mute: false,
            enableCaption: true,
          ),
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _mensajeVideo =
            'No tienes acceso aprobado o el enlace del partido no está disponible.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargandoVideo = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? usuario = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Partido en vivo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _EncabezadoPartido(partido: widget.partido),
              const SizedBox(height: 22),
              if (usuario == null)
                _BloqueoAuth(onIrAuth: () => context.push('/auth'))
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _streamSuscripcion(usuario.id),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<Map<String, dynamic>>> snapshot,
                      ) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const _CargandoAcceso();
                        }

                        if (snapshot.hasError) {
                          return _MensajeAcceso(
                            icono: Icons.error_outline_rounded,
                            titulo: 'No se pudo verificar el acceso',
                            mensaje: 'Revisa tu conexión e intenta nuevamente.',
                          );
                        }

                        final List<Map<String, dynamic>> registros =
                            snapshot.data ?? <Map<String, dynamic>>[];
                        final SubscriptionRecord? suscripcion =
                            registros.isEmpty
                            ? null
                            : SubscriptionRecord.fromMap(registros.first);

                        if (suscripcion == null) {
                          return _BloqueoPago(
                            partido: widget.partido,
                            onComprar: () => context.push(
                              '/matches/${widget.partido.id}/payment',
                            ),
                          );
                        }

                        if (suscripcion.estaPendiente) {
                          return const _EsperaAprobacion();
                        }

                        if (suscripcion.estaRechazado) {
                          return _MensajeAcceso(
                            icono: Icons.cancel_rounded,
                            titulo: 'Pago rechazado',
                            mensaje:
                                'La referencia o el comprobante no fueron aprobados. Contacta a soporte.',
                          );
                        }

                        if (suscripcion.estaAprobado) {
                          return _VideoDesbloqueado(
                            partido: widget.partido,
                            controller: _youtubeController,
                            cargandoVideo: _cargandoVideo,
                            mensajeVideo: _mensajeVideo,
                            onCargarVideo: _cargarVideoDesdePartido,
                          );
                        }

                        return const _MensajeAcceso(
                          icono: Icons.info_outline_rounded,
                          titulo: 'Estado no reconocido',
                          mensaje: 'El estado de la suscripción no es válido.',
                        );
                      },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EncabezadoPartido extends StatelessWidget {
  const _EncabezadoPartido({required this.partido});

  final MatchEvent partido;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF0E1624), Color(0xFF121C2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _EstadoPartido(estado: partido.status),
              const Spacer(),
              Text(
                partido.competition,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: <Widget>[
              Expanded(
                child: _Equipo(
                  nombre: partido.localTeam,
                  alineacion: TextAlign.left,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'VS',
                  style: TextStyle(
                    color: AppColors.orange,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Expanded(
                child: _Equipo(
                  nombre: partido.visitorTeam,
                  alineacion: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: <Widget>[
              const Icon(Icons.access_time_rounded, color: AppColors.orange),
              const SizedBox(width: 10),
              Text(
                '${partido.dateLabel} • ${partido.timeLabel}',
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EstadoPartido extends StatelessWidget {
  const _EstadoPartido({required this.estado});

  final MatchStatus estado;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: estado.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: estado.color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            estado.icon,
            color: estado.color,
            size: estado == MatchStatus.live ? 10 : 16,
          ),
          const SizedBox(width: 7),
          Text(
            estado.label,
            style: TextStyle(
              color: estado.color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Equipo extends StatelessWidget {
  const _Equipo({required this.nombre, required this.alineacion});

  final String nombre;
  final TextAlign alineacion;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alineacion == TextAlign.left
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: <Widget>[
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.cardElevated,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.divider),
          ),
          child: const Icon(
            Icons.sports_soccer,
            color: AppColors.orange,
            size: 34,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          nombre,
          textAlign: alineacion,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _BloqueoAuth extends StatelessWidget {
  const _BloqueoAuth({required this.onIrAuth});

  final VoidCallback onIrAuth;

  @override
  Widget build(BuildContext context) {
    return _PanelAcceso(
      icono: Icons.login_rounded,
      titulo: 'Inicia sesión para continuar',
      mensaje:
          'Necesitas una cuenta para comprar acceso y ver tu estado de pago.',
      hijo: ClaymorphismButton(
        text: 'Ir a autenticación',
        icon: Icons.person_outline_rounded,
        onTap: onIrAuth,
      ),
    );
  }
}

class _BloqueoPago extends StatelessWidget {
  const _BloqueoPago({required this.partido, required this.onComprar});

  final MatchEvent partido;
  final VoidCallback onComprar;

  @override
  Widget build(BuildContext context) {
    return _PanelAcceso(
      icono: Icons.shopping_cart_rounded,
      titulo: 'Acceso no comprado',
      mensaje:
          'Compra el acceso con Pago Móvil y sube tu comprobante para activar la revisión.',
      hijo: Column(
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(Icons.price_check_rounded, color: AppColors.orange),
              SizedBox(width: 8),
              Text(
                'Precio del evento',
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            partido.price,
            style: const TextStyle(
              color: AppColors.neonGreen,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          ClaymorphismButton(
            text: 'Comprar Acceso',
            icon: Icons.payment_rounded,
            onTap: onComprar,
          ),
        ],
      ),
    );
  }
}

class _EsperaAprobacion extends StatelessWidget {
  const _EsperaAprobacion();

  @override
  Widget build(BuildContext context) {
    return _PanelAcceso(
      icono: Icons.hourglass_bottom_rounded,
      titulo: 'Esperando aprobación',
      mensaje:
          'Tu comprobante fue recibido. El administrador validará el Pago Móvil desde Supabase.',
      hijo: const Text(
        'Esta pantalla se actualiza en tiempo real con StreamBuilder.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted),
      ),
    );
  }
}

class _VideoDesbloqueado extends StatefulWidget {
  const _VideoDesbloqueado({
    required this.partido,
    required this.controller,
    required this.cargandoVideo,
    required this.mensajeVideo,
    required this.onCargarVideo,
  });

  final MatchEvent partido;
  final YoutubePlayerController? controller;
  final bool cargandoVideo;
  final String? mensajeVideo;
  final VoidCallback onCargarVideo;

  @override
  State<_VideoDesbloqueado> createState() => _VideoDesbloqueadoState();
}

class _VideoDesbloqueadoState extends State<_VideoDesbloqueado> {
  @override
  void initState() {
    super.initState();
    widget.onCargarVideo();
  }

  @override
  void didUpdateWidget(covariant _VideoDesbloqueado oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      widget.onCargarVideo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.neonGreen.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.neonGreen.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.lock_open_rounded, color: AppColors.neonGreen),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Acceso aprobado',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'El video solo se renderiza cuando Supabase devuelve estado aprobado.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (widget.controller == null && !widget.cargandoVideo)
          _PanelAcceso(
            icono: Icons.play_circle_outline_rounded,
            titulo: 'Video listo para cargar',
            mensaje:
                widget.mensajeVideo ??
                'Toca el botón para cargar el enlace seguro.',
            hijo: ClaymorphismButton(
              text: 'Cargar video',
              icon: Icons.play_arrow_rounded,
              onTap: widget.onCargarVideo,
            ),
          )
        else if (widget.cargandoVideo)
          const _CargandoAcceso()
        else if (widget.mensajeVideo != null)
          _PanelAcceso(
            icono: Icons.warning_rounded,
            titulo: 'No se pudo cargar el video',
            mensaje: widget.mensajeVideo!,
            hijo: ClaymorphismButton(
              text: 'Reintentar',
              icon: Icons.refresh_rounded,
              onTap: widget.onCargarVideo,
            ),
          )
        else if (widget.controller != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: YoutubePlayer(
              controller: widget.controller!,
              showVideoProgressIndicator: true,
              progressIndicatorColor: AppColors.orange,
              bottomActions: const <Widget>[
                CurrentPosition(),
                ProgressBar(isExpanded: true),
                RemainingDuration(),
              ],
            ),
          ),
      ],
    );
  }
}

class _PanelAcceso extends StatelessWidget {
  const _PanelAcceso({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    required this.hijo,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final Widget hijo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: <Widget>[
          Icon(icono, color: AppColors.neonGreen, size: 44),
          const SizedBox(height: 16),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 22),
          hijo,
        ],
      ),
    );
  }
}

class _CargandoAcceso extends StatelessWidget {
  const _CargandoAcceso();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Column(
        children: <Widget>[
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Verificando acceso en tiempo real...',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _MensajeAcceso extends StatelessWidget {
  const _MensajeAcceso({
    required this.icono,
    required this.titulo,
    required this.mensaje,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return _PanelAcceso(
      icono: icono,
      titulo: titulo,
      mensaje: mensaje,
      hijo: const SizedBox.shrink(),
    );
  }
}
