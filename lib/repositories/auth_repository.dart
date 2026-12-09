import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/perfil.dart';

/// Registro, inicio y cierre de sesión con Supabase Auth (correo y contraseña).
class AuthRepository {
  SupabaseClient get _client => Supabase.instance.client;

  User? get usuarioActual => _client.auth.currentUser;

  Session? get sesionActual => _client.auth.currentSession;

  Stream<AuthState> get cambiosDeSesion => _client.auth.onAuthStateChange;

  Future<void> iniciarSesion(String correo, String contrasena) async {
    await _client.auth.signInWithPassword(
      email: correo.trim(),
      password: contrasena,
    );
  }

  /// Crea la cuenta con su rol. El perfil lo crea un trigger en la base de
  /// datos con el nombre y el rol enviados en `data`.
  /// Devuelve true si la cuenta quedó con sesión iniciada, o false si
  /// Supabase pide confirmar el correo antes de entrar.
  Future<bool> registrarse({
    required String correo,
    required String contrasena,
    required String nombre,
    required Rol rol,
  }) async {
    final respuesta = await _client.auth.signUp(
      email: correo.trim(),
      password: contrasena,
      data: {'nombre': nombre.trim(), 'rol': rol.valor},
    );
    return respuesta.session != null;
  }

  Future<void> cerrarSesion() => _client.auth.signOut();
}
