import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_environment.dart';

class SupabaseInitializer {
  const SupabaseInitializer._();

  static Future<void> initialize() async {
    if (!SupabaseEnvironment.tieneConfiguracionValida) {
      debugPrint(
        'Configura Supabase con: flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
      );
      return;
    }

    await Supabase.initialize(
      url: SupabaseEnvironment.supabaseUrl,
      publishableKey: SupabaseEnvironment.supabaseAnonKey,
    );
  }
}
