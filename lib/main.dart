import 'package:flutter/material.dart';

import 'app/router.dart';
import 'core/supabase/supabase_environment.dart';
import 'core/supabase/supabase_initializer.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseInitializer.initialize();

  runApp(
    CojedesLiveApp(
      tieneConfiguracionSupabase: SupabaseEnvironment.tieneConfiguracionValida,
    ),
  );
}

class CojedesLiveApp extends StatelessWidget {
  const CojedesLiveApp({super.key, required this.tieneConfiguracionSupabase});

  final bool tieneConfiguracionSupabase;

  @override
  Widget build(BuildContext context) {
    if (!tieneConfiguracionSupabase) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        home: const _ConfiguracionSupabaseScreen(),
      );
    }

    return MaterialApp.router(
      title: 'CojedesLive',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}

class _ConfiguracionSupabaseScreen extends StatelessWidget {
  const _ConfiguracionSupabaseScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.cloud_off_rounded, size: 64),
                const SizedBox(height: 24),
                const Text(
                  'Faltan credenciales de Supabase',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ejecuta la app con SUPABASE_URL y SUPABASE_ANON_KEY.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const Text(
                  'flutter run --dart-define=SUPABASE_URL="https://xxx.supabase.co" --dart-define=SUPABASE_ANON_KEY="xxx"',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
