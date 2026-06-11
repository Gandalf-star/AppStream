import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/claymorphism_button.dart';
import '../../models/match_event.dart';
import '../../models/subscription_record.dart';
import '../../services/receipt_upload_service.dart';
import '../../services/subscription_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.partido});

  final MatchEvent partido;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _referenciaController = TextEditingController();
  final SubscriptionService _subscriptionService = SubscriptionService();
  final ReceiptUploadService _receiptUploadService = ReceiptUploadService();

  bool _cargando = false;
  bool _comprobanteSeleccionado = false;
  String? _mensajeError;
  SubscriptionRecord? _suscripcionExistente;
  XFile? _archivoComprobante;

  @override
  void dispose() {
    _referenciaController.dispose();
    super.dispose();
  }

  Future<void> _subirComprobante() async {
    final User? usuario = Supabase.instance.client.auth.currentUser;

    if (usuario == null) {
      _mostrarError('Inicia sesión para subir un comprobante.');
      return;
    }

    final String referencia = _referenciaController.text.trim();

    if (referencia.isEmpty) {
      _mostrarError('Ingresa el número de referencia del Pago Móvil.');
      return;
    }

    if (_archivoComprobante == null) {
      _mostrarError('Selecciona una imagen del comprobante.');
      return;
    }

    final SubscriptionRecord? suscripcionExistente = await _subscriptionService
        .obtenerSuscripcion(
          usuarioId: usuario.id,
          partidoId: widget.partido.databaseId,
        );

    if (suscripcionExistente != null) {
      if (!mounted) return;
      setState(() {
        _suscripcionExistente = suscripcionExistente;
      });
      return;
    }

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    String? rutaSubida;

    try {
      rutaSubida = await _receiptUploadService.subirComprobante(
        archivo: _archivoComprobante!,
        usuarioId: usuario.id,
        partidoId: widget.partido.databaseId,
      );

      await _subscriptionService.crearSuscripcionPendiente(
        usuarioId: usuario.id,
        partidoId: widget.partido.databaseId,
        referenciaPago: referencia,
        urlComprobante: rutaSubida,
      );

      final SubscriptionRecord? suscripcionCreada = await _subscriptionService
          .obtenerSuscripcion(
            usuarioId: usuario.id,
            partidoId: widget.partido.databaseId,
          );

      if (!mounted) return;

      setState(() {
        _suscripcionExistente = suscripcionCreada;
        _comprobanteSeleccionado = false;
        _archivoComprobante = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Comprobante enviado. Esperando aprobación del administrador.',
          ),
          backgroundColor: AppColors.orange,
        ),
      );
    } on StorageException catch (error) {
      if (rutaSubida != null) {
        await _eliminarArchivoSubido(rutaSubida);
      }

      if (!mounted) return;
      setState(() {
        _mensajeError = _mensajeDesdeErrorStorage(error);
      });
    } on PostgrestException catch (error) {
      if (rutaSubida != null) {
        await _eliminarArchivoSubido(rutaSubida);
      }

      if (!mounted) return;
      setState(() {
        _mensajeError = _mensajeDesdeErrorPostgrest(error);
      });
    } catch (error) {
      if (rutaSubida != null) {
        await _eliminarArchivoSubido(rutaSubida);
      }

      if (!mounted) return;
      setState(() {
        _mensajeError = 'No se pudo completar la carga. Intenta nuevamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Future<void> _seleccionarImagen() async {
    final XFile? archivo = await _receiptUploadService.seleccionarComprobante();

    if (!mounted) return;

    setState(() {
      _archivoComprobante = archivo;
      _comprobanteSeleccionado = archivo != null;
    });
  }

  Future<void> _eliminarArchivoSubido(String urlComprobante) async {
    try {
      final Uri uri = Uri.parse(urlComprobante);
      final List<String> segmentos = uri.pathSegments;
      final int indiceBucket = segmentos.indexOf(ReceiptUploadService.bucket);

      if (indiceBucket == -1 || indiceBucket + 1 >= segmentos.length) {
        return;
      }

      final String rutaArchivo = segmentos
          .sublist(indiceBucket + 1)
          .map(Uri.decodeComponent)
          .join('/');

      await Supabase.instance.client.storage
          .from(ReceiptUploadService.bucket)
          .remove(<String>[rutaArchivo]);
    } catch (_) {}
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;

    setState(() {
      _mensajeError = mensaje;
    });
  }

  String _mensajeDesdeErrorStorage(StorageException error) {
    if (error.message.toLowerCase().contains('bucket')) {
      return 'El bucket comprobantes-pago no existe en Supabase. Ejecuta supabase_schema.sql.';
    }

    return error.message;
  }

  String _mensajeDesdeErrorPostgrest(PostgrestException error) {
    if (error.code == '23505') {
      return 'Ya existe una solicitud para este partido. Espera la aprobación.';
    }

    if (error.message.toLowerCase().contains('bucket')) {
      return 'El bucket comprobantes-pago no existe en Supabase. Ejecuta supabase_schema.sql.';
    }

    return error.message;
  }

  @override
  Widget build(BuildContext context) {
    final User? usuario = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Subir Comprobante')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _ResumenPago(partido: widget.partido),
              const SizedBox(height: 20),
              if (usuario == null)
                _PanelPago(
                  icono: Icons.login_rounded,
                  titulo: 'Inicia sesión',
                  mensaje: 'Necesitas una cuenta para registrar tu Pago Móvil.',
                  hijo: ClaymorphismButton(
                    text: 'Ir a autenticación',
                    icon: Icons.person_outline_rounded,
                    onTap: () => context.push('/auth'),
                  ),
                )
              else if (_suscripcionExistente != null)
                _EstadoSuscripcion(suscripcion: _suscripcionExistente!)
              else
                _FormularioComprobante(
                  referenciaController: _referenciaController,
                  comprobanteSeleccionado: _comprobanteSeleccionado,
                  cargando: _cargando,
                  mensajeError: _mensajeError,
                  onSeleccionarImagen: _seleccionarImagen,
                  onSubirComprobante: _subirComprobante,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumenPago extends StatelessWidget {
  const _ResumenPago({required this.partido});

  final MatchEvent partido;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF0E1624), Color(0xFF121C2B)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: AppColors.orange,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Acceso al evento',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      partido.title,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Fecha',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${partido.dateLabel} • ${partido.timeLabel}',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const Text(
                      'Precio',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      partido.price,
                      style: const TextStyle(
                        color: AppColors.neonGreen,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormularioComprobante extends StatelessWidget {
  const _FormularioComprobante({
    required this.referenciaController,
    required this.comprobanteSeleccionado,
    required this.cargando,
    required this.mensajeError,
    required this.onSeleccionarImagen,
    required this.onSubirComprobante,
  });

  final TextEditingController referenciaController;
  final bool comprobanteSeleccionado;
  final bool cargando;
  final String? mensajeError;
  final VoidCallback onSeleccionarImagen;
  final VoidCallback onSubirComprobante;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PanelPago(
          icono: Icons.payment_rounded,
          titulo: 'Pago Móvil manual',
          mensaje:
              'Realiza el Pago Móvil y registra la referencia junto con la captura del comprobante.',
          hijo: Column(
            children: <Widget>[
              TextField(
                controller: referenciaController,
                keyboardType: TextInputType.number,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Número de referencia',
                  hintText: 'Ej. 04581234567',
                  prefixIcon: Icon(Icons.receipt_long_rounded),
                ),
              ),
              const SizedBox(height: 16),
              ClaymorphismButton(
                text: comprobanteSeleccionado
                    ? 'Comprobante listo'
                    : 'Seleccionar imagen',
                icon: Icons.photo_library_rounded,
                onTap: cargando ? null : onSeleccionarImagen,
              ),
              if (mensajeError != null) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.red.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    mensajeError!,
                    style: const TextStyle(color: AppColors.text),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ClaymorphismButton(
                text: cargando ? 'Enviando...' : 'Subir comprobante',
                icon: Icons.cloud_upload_rounded,
                isLoading: cargando,
                onTap: cargando ? null : onSubirComprobante,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PanelPago extends StatelessWidget {
  const _PanelPago({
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

class _EstadoSuscripcion extends StatelessWidget {
  const _EstadoSuscripcion({required this.suscripcion});

  final SubscriptionRecord suscripcion;

  @override
  Widget build(BuildContext context) {
    final bool pendiente = suscripcion.estaPendiente;
    final bool aprobado = suscripcion.estaAprobado;
    final bool rechazado = suscripcion.estaRechazado;

    return _PanelPago(
      icono: pendiente
          ? Icons.hourglass_bottom_rounded
          : aprobado
          ? Icons.lock_open_rounded
          : rechazado
          ? Icons.cancel_rounded
          : Icons.info_outline_rounded,
      titulo: pendiente
          ? 'Esperando aprobación'
          : aprobado
          ? 'Acceso aprobado'
          : rechazado
          ? 'Pago rechazado'
          : 'Estado pendiente',
      mensaje: pendiente
          ? 'El administrador revisará tu Pago Móvil desde el panel de Supabase.'
          : aprobado
          ? 'Tu acceso fue aprobado. Ya puedes ver el partido.'
          : rechazado
          ? 'La referencia o el comprobante no fueron aprobados.'
          : 'El estado de tu pago aún no está definido.',
      hijo: ClaymorphismButton(
        text: aprobado ? 'Ver partido' : 'Volver al partido',
        icon: aprobado ? Icons.play_arrow_rounded : Icons.arrow_back_rounded,
        color: aprobado ? AppColors.neonGreen : AppColors.orange,
        onTap: () => context.pop(),
      ),
    );
  }
}
