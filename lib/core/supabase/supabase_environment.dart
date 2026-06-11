import '../../config/supabase_config.dart';

class SupabaseEnvironment {
  const SupabaseEnvironment._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: SupabaseGeneratedConfig.supabaseUrl,
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: SupabaseGeneratedConfig.supabaseAnonKey,
  );

  static bool get tieneConfiguracionValida {
    return supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  }
}
