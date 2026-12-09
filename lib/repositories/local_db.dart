import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/mascota.dart';

/// Base de datos local (SQLite con sqflite) del teléfono. Tiene dos usos:
///
/// 1. `mascotas_cache`: copia de las mascotas del dueño para verlas sin
///    internet.
/// 2. `veterinarios_favoritos`: veterinarios que el dueño marcó con estrella;
///    aparecen primero al agendar citas y resaltados en el mapa.
///
/// sqflite no funciona en Flutter web; ahí se usa una memoria temporal para
/// que la app no falle (los datos no persisten en ese caso).
class LocalDb {
  Database? _db;
  final Map<String, String> _memMascotas = {};
  final Map<String, Set<String>> _memFavoritos = {};

  Future<void> abrir() async {
    if (kIsWeb) return;
    _db = await openDatabase(
      p.join(await getDatabasesPath(), 'petcare.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE mascotas_cache (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            datos TEXT NOT NULL,
            orden INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE veterinarios_favoritos (
            dueno_id TEXT NOT NULL,
            veterinario_id TEXT NOT NULL,
            agregado TEXT NOT NULL,
            PRIMARY KEY (dueno_id, veterinario_id)
          )''');
      },
    );
  }

  // ---------- Caché de mascotas ----------

  Future<void> guardarMascotas(String userId, List<Mascota> mascotas) async {
    final db = _db;
    if (db == null) {
      _memMascotas[userId] = jsonEncode(
        mascotas.map((m) => m.toCache()).toList(),
      );
      return;
    }
    await db.transaction((txn) async {
      await txn.delete(
        'mascotas_cache',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      for (var i = 0; i < mascotas.length; i++) {
        await txn.insert('mascotas_cache', {
          'id': mascotas[i].id,
          'user_id': userId,
          'datos': jsonEncode(mascotas[i].toCache()),
          'orden': i,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<List<Mascota>> leerMascotas(String userId) async {
    final db = _db;
    if (db == null) {
      final json = _memMascotas[userId];
      if (json == null) return [];
      return (jsonDecode(json) as List)
          .map((m) => Mascota.fromMap(m as Map<String, dynamic>))
          .toList();
    }
    final filas = await db.query(
      'mascotas_cache',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'orden',
    );
    return filas
        .map(
          (f) => Mascota.fromMap(
            jsonDecode(f['datos'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // ---------- Veterinarios favoritos ----------

  Future<Set<String>> favoritos(String duenoId) async {
    final db = _db;
    if (db == null) return {...?_memFavoritos[duenoId]};
    final filas = await db.query(
      'veterinarios_favoritos',
      columns: ['veterinario_id'],
      where: 'dueno_id = ?',
      whereArgs: [duenoId],
    );
    return filas.map((f) => f['veterinario_id'] as String).toSet();
  }

  /// Agrega o quita un favorito. Devuelve true si quedó como favorito.
  Future<bool> alternarFavorito(String duenoId, String veterinarioId) async {
    final db = _db;
    if (db == null) {
      final set = _memFavoritos.putIfAbsent(duenoId, () => {});
      if (set.remove(veterinarioId)) return false;
      set.add(veterinarioId);
      return true;
    }
    final borrados = await db.delete(
      'veterinarios_favoritos',
      where: 'dueno_id = ? AND veterinario_id = ?',
      whereArgs: [duenoId, veterinarioId],
    );
    if (borrados > 0) return false;
    await db.insert('veterinarios_favoritos', {
      'dueno_id': duenoId,
      'veterinario_id': veterinarioId,
      'agregado': DateTime.now().toIso8601String(),
    });
    return true;
  }
}
