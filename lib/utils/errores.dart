import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Convierte cualquier error en un mensaje comprensible para el usuario.
String mensajeError(Object error) {
  if (error is AuthException) {
    switch (error.message) {
      case 'Invalid login credentials':
        return 'Correo o contraseña incorrectos';
      case 'Email not confirmed':
        return 'Confirma tu correo antes de iniciar sesión';
      case 'User already registered':
        return 'Ya existe una cuenta con ese correo';
    }
    return error.message;
  }
  if (error is PostgrestException) {
    if (error.code == '42501') {
      return 'No tienes permiso para hacer esta acción';
    }
    if (error.code == 'PGRST116') return 'El registro ya no existe';
    return 'Error en la base de datos: ${error.message}';
  }
  if (error is TimeoutException ||
      error.toString().contains('SocketException') ||
      error.toString().contains('Failed host lookup') ||
      error.toString().contains('ClientException')) {
    return 'No se pudo conectar. Revisa tu internet.';
  }
  if (error is StateError) return error.message;
  final texto = error.toString().replaceFirst('Exception: ', '');
  return texto.isEmpty ? 'Ocurrió un error inesperado' : texto;
}
