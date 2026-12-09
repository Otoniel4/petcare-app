import 'package:flutter/foundation.dart';

import '../models/cita.dart';
import '../models/perfil.dart';
import '../repositories/cita_repository.dart';
import '../utils/errores.dart';

/// Citas del usuario según su rol: el dueño ve las que agendó y el
/// veterinario ve su agenda y cambia el estado de cada cita.
class CitasViewModel extends ChangeNotifier {
  CitasViewModel(this._repo, this.rol);

  final CitaRepository _repo;
  final Rol rol;

  List<Cita> _citas = [];
  bool _cargando = false;
  String? _error;

  bool get cargando => _cargando;
  String? get error => _error;

  /// Citas pendientes o confirmadas, de la más próxima a la más lejana.
  List<Cita> get proximas =>
      _citas.where((c) => c.estado.activa).toList()
        ..sort((a, b) => a.fecha.compareTo(b.fecha));

  /// Citas completadas o canceladas, de la más reciente a la más antigua.
  List<Cita> get historial =>
      _citas.where((c) => !c.estado.activa).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _citas = rol == Rol.veterinario
          ? await _repo.agendaDelVeterinario()
          : await _repo.citasDelDueno();
    } catch (e) {
      _error = mensajeError(e);
    }
    _cargando = false;
    notifyListeners();
  }

  Future<String?> cambiarEstado(
    Cita cita,
    EstadoCita estado, {
    String? notas,
  }) async {
    try {
      await _repo.cambiarEstado(cita.id!, estado, notas: notas);
      await cargar();
      return null;
    } catch (e) {
      return mensajeError(e);
    }
  }
}
