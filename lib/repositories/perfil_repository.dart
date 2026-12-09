import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/perfil.dart';

/// Perfiles de usuario (tabla `perfiles`) y lista de veterinarios.
class PerfilRepository {
  SupabaseClient get _db => Supabase.instance.client;

  /// Perfil del usuario con sesión. Si no existe (cuenta creada antes de
  /// los roles), lo crea como dueño con los datos guardados al registrarse.
  Future<Perfil> obtenerMiPerfil() async {
    final usuario = _db.auth.currentUser!;
    final fila = await _db
        .from('perfiles')
        .select()
        .eq('id', usuario.id)
        .maybeSingle();
    if (fila != null) return Perfil.fromMap(fila);

    final meta = usuario.userMetadata ?? {};
    final nueva = await _db
        .from('perfiles')
        .insert({
          'id': usuario.id,
          'nombre': meta['nombre'] ?? usuario.email?.split('@').first ?? '',
          'rol': Rol.desde(meta['rol'] as String?).valor,
        })
        .select()
        .single();
    return Perfil.fromMap(nueva);
  }

  Future<Perfil> actualizar(Perfil perfil) async {
    final fila = await _db
        .from('perfiles')
        .update(perfil.toMap())
        .eq('id', perfil.id)
        .select()
        .single();
    return Perfil.fromMap(fila);
  }

  Future<List<Perfil>> listarVeterinarios() async {
    final filas = await _db
        .from('perfiles')
        .select()
        .eq('rol', Rol.veterinario.valor)
        .order('nombre');
    return filas.map(Perfil.fromMap).toList();
  }
}
