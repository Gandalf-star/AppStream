import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  AuthService({SupabaseClient? cliente})
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  User? get usuarioActual {
    return _cliente.auth.currentUser;
  }

  Stream<User?> get cambiosAuth {
    return _cliente.auth.onAuthStateChange.map((datos) => datos.session?.user);
  }

  Future<AuthResponse> registrar({
    required String correo,
    required String contrasena,
  }) {
    return _cliente.auth.signUp(email: correo.trim(), password: contrasena);
  }

  Future<AuthResponse> iniciarSesion({
    required String correo,
    required String contrasena,
  }) {
    return _cliente.auth.signInWithPassword(
      email: correo.trim(),
      password: contrasena,
    );
  }

  Future<void> cerrarSesion() async {
    await _cliente.auth.signOut();
  }
}
