import 'package:flutter/foundation.dart';

import '../models/cita.dart';
import '../models/mascota.dart';
import '../models/vacuna.dart';
import '../repositories/cita_repository.dart';
import '../repositories/mascota_repository.dart';
import '../utils/errores.dart';

/// Detalle de una mascota: datos, vacunas e historial de citas.
/// Lo usan el dueño (puede editar todo) y el veterinario que la atiende
/// (puede consultar y registrar vacunas).
class MascotaDetalleViewModel extends ChangeNotifier {
  MascotaDetalleViewModel(this._mascotas, this._citas, this.mascotaId);

  final MascotaRepository _mascotas;
  final CitaRepository _citas;
  final String mascotaId;

  Mascota? _mascota;
  List<Vacuna> _vacunas = [];
  List<Cita> _historial = [];
  bool _cargando = true;
  String? _error;

  Mascota? get mascota => _mascota;
  List<Vacuna> get vacunas => _vacunas;
  List<Cita> get historial => _historial;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final resultados = await Future.wait([
        _mascotas.obtener(mascotaId),
        _mascotas.listarVacunas(mascotaId),
        _citas.citasDeMascota(mascotaId),
      ]);
      _mascota = resultados[0] as Mascota;
      _vacunas = resultados[1] as List<Vacuna>;
      _historial = resultados[2] as List<Cita>;
    } catch (e) {
      _error = mensajeError(e);
    }
    _cargando = false;
    notifyListeners();
  }

  Future<String?> registrarVacuna(Vacuna vacuna) async {
    try {
      await _mascotas.crearVacuna(vacuna);
      _vacunas = await _mascotas.listarVacunas(mascotaId);
      notifyListeners();
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }

  Future<String?> eliminarVacuna(Vacuna vacuna) async {
    try {
      await _mascotas.eliminarVacuna(vacuna.id!);
      _vacunas = await _mascotas.listarVacunas(mascotaId);
      notifyListeners();
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }
}
