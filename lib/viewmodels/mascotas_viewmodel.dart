import 'package:flutter/foundation.dart';

import '../models/mascota.dart';
import '../repositories/imagen_repository.dart';
import '../repositories/mascota_repository.dart';
import '../utils/errores.dart';

/// Lista de mascotas del dueño y operaciones de crear / editar / eliminar.
class MascotasViewModel extends ChangeNotifier {
  MascotasViewModel(this._repo, this._imagenes);

  final MascotaRepository _repo;
  final ImagenRepository _imagenes;

  List<Mascota> _mascotas = [];
  bool _cargando = false;
  bool _desdeCache = false;
  String? _usuario;
  String? _error;

  List<Mascota> get mascotas => _mascotas;
  bool get cargando => _cargando;
  bool get desdeCache => _desdeCache;
  String? get error => _error;

  Future<void> cargar() async {
    if (_usuario != _repo.usuarioActual) {
      // Cambió la cuenta: no mostrar las mascotas del usuario anterior.
      _usuario = _repo.usuarioActual;
      _mascotas = [];
    }
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _repo.listarMisMascotas();
      _mascotas = r.mascotas;
      _desdeCache = r.desdeCache;
    } catch (e) {
      _error = mensajeError(e);
    }
    _cargando = false;
    notifyListeners();
  }

  /// Guarda la mascota (nueva o editada). Si viene [foto], primero la sube a
  /// Cloudinary y guarda su URL. Devuelve un mensaje de error o null.
  Future<String?> guardar(
    Mascota mascota, {
    Uint8List? foto,
    String? nombreFoto,
  }) async {
    try {
      var aGuardar = mascota;
      if (foto != null) {
        final url = await _imagenes.subirFotoMascota(
          foto,
          nombreFoto ?? 'mascota.jpg',
        );
        aGuardar = Mascota(
          id: mascota.id,
          nombre: mascota.nombre,
          especie: mascota.especie,
          raza: mascota.raza,
          fechaNacimiento: mascota.fechaNacimiento,
          peso: mascota.peso,
          fotoUrl: url,
        );
      }
      if (aGuardar.id == null) {
        await _repo.crearMascota(aGuardar);
      } else {
        await _repo.actualizarMascota(aGuardar);
      }
      await cargar();
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }

  Future<String?> eliminar(String id) async {
    try {
      await _repo.eliminarMascota(id);
      await cargar();
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }

  Mascota? buscar(String id) {
    for (final m in _mascotas) {
      if (m.id == id) return m;
    }
    return null;
  }
}
