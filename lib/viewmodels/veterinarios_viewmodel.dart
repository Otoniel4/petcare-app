import 'package:flutter/foundation.dart';

import '../models/perfil.dart';
import '../repositories/local_db.dart';
import '../repositories/perfil_repository.dart';
import '../utils/errores.dart';

/// Lista de veterinarios (nube) con los favoritos del dueño (SQLite local).
/// Lo usan el mapa y el formulario para agendar citas.
class VeterinariosViewModel extends ChangeNotifier {
  VeterinariosViewModel(this._perfiles, this._local, this._duenoId);

  final PerfilRepository _perfiles;
  final LocalDb _local;
  final String _duenoId;

  List<Perfil> _veterinarios = [];
  Set<String> _favoritos = {};
  bool _cargando = false;
  String? _error;

  bool get cargando => _cargando;
  String? get error => _error;
  Set<String> get favoritos => _favoritos;

  /// Favoritos primero, luego por nombre.
  List<Perfil> get veterinarios => [..._veterinarios]
    ..sort((a, b) {
      final fa = _favoritos.contains(a.id) ? 0 : 1;
      final fb = _favoritos.contains(b.id) ? 0 : 1;
      if (fa != fb) return fa - fb;
      return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
    });

  List<Perfil> get conUbicacion =>
      veterinarios.where((v) => v.tieneUbicacion).toList();

  bool esFavorito(String id) => _favoritos.contains(id);

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _favoritos = await _local.favoritos(_duenoId);
      _veterinarios = await _perfiles.listarVeterinarios();
    } catch (e) {
      _error = mensajeError(e);
    }
    _cargando = false;
    notifyListeners();
  }

  Future<bool> alternarFavorito(String veterinarioId) async {
    final ahora = await _local.alternarFavorito(_duenoId, veterinarioId);
    _favoritos = await _local.favoritos(_duenoId);
    notifyListeners();
    return ahora;
  }
}
