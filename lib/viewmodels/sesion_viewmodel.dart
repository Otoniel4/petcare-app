import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/perfil.dart';
import '../repositories/auth_repository.dart';
import '../repositories/perfil_repository.dart';
import '../utils/errores.dart';

enum EstadoSesion { cargando, sinSesion, lista, error }

/// Estado global de la sesión: si hay usuario, su perfil y su rol.
/// El router escucha este ViewModel para decidir qué pantallas mostrar.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this._auth, this._perfiles) {
    _sub = _auth.cambiosDeSesion.listen(_alCambiarSesion);
    if (_auth.sesionActual == null) {
      _estado = EstadoSesion.sinSesion;
    } else {
      cargarPerfil();
    }
  }

  final AuthRepository _auth;
  final PerfilRepository _perfiles;
  late final StreamSubscription<AuthState> _sub;

  EstadoSesion _estado = EstadoSesion.cargando;
  Perfil? _perfil;
  String? _error;

  EstadoSesion get estado => _estado;
  Perfil? get perfil => _perfil;
  String? get error => _error;
  String get correo => _auth.usuarioActual?.email ?? '';
  bool get esVeterinario => _perfil?.esVeterinario ?? false;

  void _alCambiarSesion(AuthState cambio) {
    switch (cambio.event) {
      case AuthChangeEvent.signedIn:
        if (_estado != EstadoSesion.lista ||
            _perfil?.id != cambio.session?.user.id) {
          cargarPerfil();
        }
      case AuthChangeEvent.signedOut:
        // El perfil anterior se conserva hasta el próximo inicio de sesión
        // para que las pantallas que se están cerrando no queden sin datos;
        // el router lleva al login al cambiar el estado.
        _estado = EstadoSesion.sinSesion;
        notifyListeners();
      default:
        break;
    }
  }

  Future<void> cargarPerfil() async {
    _estado = EstadoSesion.cargando;
    _error = null;
    notifyListeners();
    try {
      _perfil = await _perfiles.obtenerMiPerfil();
      _estado = EstadoSesion.lista;
    } catch (e) {
      _error = mensajeError(e);
      _estado = EstadoSesion.error;
    }
    notifyListeners();
  }

  /// Devuelve un mensaje de error o null si todo salió bien.
  Future<String?> iniciarSesion(String correo, String contrasena) async {
    try {
      await _auth.iniciarSesion(correo, contrasena);
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }

  /// Devuelve (error, requiereConfirmacion).
  Future<(String?, bool)> registrarse({
    required String correo,
    required String contrasena,
    required String nombre,
    required Rol rol,
  }) async {
    try {
      final conSesion = await _auth.registrarse(
        correo: correo,
        contrasena: contrasena,
        nombre: nombre,
        rol: rol,
      );
      return (null, !conSesion);
    } catch (e) {
      return (mensajeError(e), false);
    }
  }

  Future<String?> guardarPerfil(Perfil perfil) async {
    try {
      _perfil = await _perfiles.actualizar(perfil);
      notifyListeners();
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }

  Future<void> cerrarSesion() => _auth.cerrarSesion();

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
