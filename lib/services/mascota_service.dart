import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/mascota.dart';
import '../models/vacuna.dart';

/// Lectura y escritura de mascotas y vacunas en Supabase.
/// Las políticas RLS hacen que cada usuario vea solo sus propios datos.
class MascotaService {
  SupabaseClient get _db => Supabase.instance.client;

  Future<List<Mascota>> listarMascotas() async {
    final filas = await _db
        .from('mascotas')
        .select()
        .order('created_at', ascending: true);
    return filas.map(Mascota.fromMap).toList();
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
