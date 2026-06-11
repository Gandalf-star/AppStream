import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/claymorphism_button.dart';
import '../../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();

  late final TabController _tabController;
  bool _cargando = false;
  String? _mensajeError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _procesarAuth() async {
    final correo = _correoController.text.trim();
    final contrasena = _contrasenaController.text;

    if (correo.isEmpty || contrasena.length < 6) {
      setState(() {
        _mensajeError =
            'Ingresa un correo válido y una contraseña de al menos 6 caracteres.';
      });
      return;
    }

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    try {
      final bool esRegistro = _tabController.index == 1;
      final AuthResponse respuesta = esRegistro
          ? await _authService.registrar(correo: correo, contrasena: contrasena)
          : await _authService.iniciarSesion(
              correo: correo,
              contrasena: contrasena,
            );

      if (!mounted) return;

      if (respuesta.user == null) {
        setState(() {
          _mensajeError = 'No se pudo completar la autenticación.';
        });
        return;
      }

      context.go('/');
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _mensajeError = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _mensajeError = 'Ocurrió un error inesperado. Intenta nuevamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso CojedesLive')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 24),
              const Text(
                'Inicia sesión o crea tu cuenta',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Usa tu correo para gestionar pagos y acceder a los partidos aprobados.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 28),
              TabBar(
                controller: _tabController,
                labelColor: AppColors.text,
                unselectedLabelColor: AppColors.muted,
                indicatorColor: AppColors.neonGreen,
                dividerColor: Colors.transparent,
                tabs: const <Widget>[
                  Tab(text: 'Iniciar sesión'),
                  Tab(text: 'Registrarse'),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contrasenaController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                ),
              ),
              if (_mensajeError != null) ...<Widget>[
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
                    _mensajeError!,
                    style: const TextStyle(color: AppColors.text),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ClaymorphismButton(
                text: _cargando ? 'Procesando...' : 'Continuar',
                isLoading: _cargando,
                onTap: _procesarAuth,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
