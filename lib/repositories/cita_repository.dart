import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cita.dart';

/// Citas veterinarias (tabla `citas`). Cada consulta trae también el nombre
/// de la mascota, del veterinario y del dueño.
class CitaRepository {
  SupabaseClient get _db => Supabase.instance.client;
  String get _uid => _db.auth.currentUser!.id;

  static const _columnas =
      '*, mascotas(nombre, especie), '
      'veterinario:perfiles!citas_veterinario_id_fkey(nombre, clinica), '
      'dueno:perfiles!citas_dueno_id_fkey(nombre)';

  /// Citas que el dueño agendó para sus mascotas.
  Future<List<Cita>> citasDelDueno() async {
    final filas = await _db
        .from('citas')
        .select(_columnas)
        .eq('dueno_id', _uid)
        .order('fecha');
    return filas.map(Cita.fromMap).toList();
  }

  /// Agenda del veterinario con sesión.
  Future<List<Cita>> agendaDelVeterinario() async {
    final filas = await _db
        .from('citas')
        .select(_columnas)
        .eq('veterinario_id', _uid)
        .order('fecha');
    return filas.map(Cita.fromMap).toList();
  }

  /// Historial de citas de una mascota (visible para su dueño y su veterinario).
  Future<List<Cita>> citasDeMascota(String mascotaId) async {
    final filas = await _db
        .from('citas')
        .select(_columnas)
        .eq('mascota_id', mascotaId)
        .order('fecha', ascending: false);
    return filas.map(Cita.fromMap).toList();
  }

  Future<Cita> obtener(String id) async {
    final fila = await _db
        .from('citas')
        .select(_columnas)
        .eq('id', id)
        .single();
    return Cita.fromMap(fila);
  }

  Future<void> agendar(Cita cita) => _db.from('citas').insert(cita.toMap());

  Future<void> cambiarEstado(String id, EstadoCita estado, {String? notas}) =>
      _db
          .from('citas')
          .update({'estado': estado.valor, 'notas': ?notas})
          .eq('id', id);
}
