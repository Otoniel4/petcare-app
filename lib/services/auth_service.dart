import 'package:supabase_flutter/supabase_flutter.dart';

/// Registro, inicio y cierre de sesión con Supabase Auth (correo y contraseña).
class AuthService {
  SupabaseClient get _client => Supabase.instance.client;

  User? get usuarioActual => _client.auth.currentUser;

  Stream<AuthState> get cambiosDeSesion => _client.auth.onAuthStateChange;

  Future<void> iniciarSesion(String correo, String contrasena) async {
    await _client.auth.signInWithPassword(
      email: correo.trim(),
      password: contrasena,
    );
  }

  /// Devuelve true si la cuenta quedó con sesión iniciada, o false si
  /// Supabase pide confirmar el correo antes de entrar.
  Future<bool> registrarse(String correo, String contrasena) async {
    final respuesta = await _client.auth.signUp(
      email: correo.trim(),
      password: contrasena,
    );
    return respuesta.session != null;
  }

  Future<void> cerrarSesion() => _client.auth.signOut();
}
