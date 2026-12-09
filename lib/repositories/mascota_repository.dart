import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/mascota.dart';
import '../models/vacuna.dart';
import 'local_db.dart';

/// Lectura y escritura de mascotas y vacunas en Supabase.
/// Las políticas RLS hacen que el dueño vea solo sus mascotas y el
/// veterinario solo las que tienen una cita con él.
///
/// La lista de mascotas se guarda también en SQLite para poder verla sin
/// conexión.
class MascotaRepository {
  MascotaRepository(this._local);

  final LocalDb _local;
  SupabaseClient get _db => Supabase.instance.client;
  String get _uid => _db.auth.currentUser!.id;
  String? get usuarioActual => _db.auth.currentUser?.id;

  /// Devuelve las mascotas del dueño desde la nube y actualiza la caché.
  /// Si no hay internet, devuelve las guardadas en el teléfono y marca
  /// [desdeCache] como true.
  Future<({List<Mascota> mascotas, bool desdeCache})>
  listarMisMascotas() async {
    try {
      final filas = await _db
          .from('mascotas')
          .select()
          .eq('user_id', _uid)
          .order('created_at', ascending: true);
      final mascotas = filas.map(Mascota.fromMap).toList();
      await _local.guardarMascotas(_uid, mascotas);
      return (mascotas: mascotas, desdeCache: false);
    } catch (e) {
      final guardadas = await _local.leerMascotas(_uid);
      if (guardadas.isEmpty) rethrow;
      return (mascotas: guardadas, desdeCache: true);
    }
  }

  Future<Mascota> obtener(String id) async {
    final fila = await _db.from('mascotas').select().eq('id', id).single();
    return Mascota.fromMap(fila);
  }

  Future<void> crearMascota(Mascota mascota) =>
      _db.from('mascotas').insert(mascota.toMap());

  Future<void> actualizarMascota(Mascota mascota) =>
      _db.from('mascotas').update(mascota.toMap()).eq('id', mascota.id!);

  Future<void> eliminarMascota(String id) =>
      _db.from('mascotas').delete().eq('id', id);

  Future<List<Vacuna>> listarVacunas(String mascotaId) async {
    final filas = await _db
        .from('vacunas')
        .select()
        .eq('mascota_id', mascotaId)
        .order('fecha_aplicada', ascending: false);
    return filas.map(Vacuna.fromMap).toList();
  }

  Future<void> crearVacuna(Vacuna vacuna) =>
      _db.from('vacunas').insert(vacuna.toMap());

  Future<void> eliminarVacuna(String id) =>
      _db.from('vacunas').delete().eq('id', id);
}
