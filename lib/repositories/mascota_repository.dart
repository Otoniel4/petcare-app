import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/mascota.dart';
import '../models/vacuna.dart';
import 'local_db.dart';

/// Lectura y escritura de mascotas y vacunas en Supabase.
///
/// Las políticas RLS deciden qué ve cada uno: el dueño ve solo sus mascotas
/// y el veterinario ve los pacientes que registró o que tienen cita con él.
/// Solo el veterinario puede crear, editar o eliminar mascotas y vacunas.
///
/// La lista se guarda también en SQLite para poder verla sin conexión.
class MascotaRepository {
  MascotaRepository(this._local);

  final LocalDb _local;
  SupabaseClient get _db => Supabase.instance.client;
  String get _uid => _db.auth.currentUser!.id;
  String? get usuarioActual => _db.auth.currentUser?.id;

  static const _columnas = '*, dueno:perfiles!mascotas_dueno_fkey(nombre)';

  /// Mascotas visibles para el usuario (dueño: las suyas; veterinario: sus
  /// pacientes) y actualiza la caché. Sin internet devuelve las guardadas
  /// en el teléfono y marca [desdeCache] como true.
  Future<({List<Mascota> mascotas, bool desdeCache})> listarMascotas() async {
    try {
      final filas = await _db
          .from('mascotas')
          .select(_columnas)
          .order('nombre', ascending: true);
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
    final fila = await _db
        .from('mascotas')
        .select(_columnas)
        .eq('id', id)
        .single();
    return Mascota.fromMap(fila);
  }

  /// Busca a un dueño registrado por su correo (solo para veterinarios).
  /// Devuelve null si no existe una cuenta de dueño con ese correo.
  Future<({String id, String nombre})?> buscarDueno(String correo) async {
    final filas = await _db.rpc(
      'buscar_dueno',
      params: {'correo': correo.trim()},
    ) as List<dynamic>;
    if (filas.isEmpty) return null;
    final fila = filas.first as Map<String, dynamic>;
    return (id: fila['id'] as String, nombre: fila['nombre'] as String? ?? '');
  }

  /// El veterinario con sesión registra al paciente y lo asigna al dueño.
  Future<void> crearMascota(Mascota mascota, {required String duenoId}) => _db
      .from('mascotas')
      .insert({...mascota.toMap(), 'user_id': duenoId, 'veterinario_id': _uid});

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
