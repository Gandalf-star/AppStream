import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/partido_route/partido_route_screen.dart';
import '../screens/partido_route/payment_route_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: <GoRoute>[
    GoRoute(
      path: '/',
      name: 'home',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/auth',
      name: 'auth',
      builder: (BuildContext context, GoRouterState state) {
        return const AuthScreen();
      },
    ),
    GoRoute(
      path: '/matches/:matchId',
      name: 'detail',
      builder: (BuildContext context, GoRouterState state) {
        return PartidoRouteScreen(matchId: state.pathParameters['matchId']!);
      },
    ),
    GoRoute(
      path: '/matches/:matchId/payment',
      name: 'payment',
      builder: (BuildContext context, GoRouterState state) {
        return PaymentRouteScreen(matchId: state.pathParameters['matchId']!);
      },
    ),
  ],
);

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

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
                Icons.sports_soccer_outlined,
                size: 64,
                color: AppColors.neonGreen,
              ),
              const SizedBox(height: 24),
              const Text(
                'El partido que buscas no está disponible.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Vuelve al inicio para ver los eventos disponibles.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Ir al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
