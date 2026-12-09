import 'package:flutter_test/flutter_test.dart';

import 'package:petcare_app/models/cita.dart';
import 'package:petcare_app/models/mascota.dart';
import 'package:petcare_app/models/perfil.dart';
import 'package:petcare_app/models/vacuna.dart';
import 'package:petcare_app/repositories/imagen_repository.dart';

void main() {
  test('Mascota se convierte desde y hacia el formato de Supabase', () {
    final m = Mascota.fromMap({
      'id': 'abc',
      'user_id': 'u1',
      'nombre': 'Firulais',
      'especie': 'Perro',
      'raza': 'Labrador',
      'fecha_nacimiento': '2023-05-10',
      'peso': 12.5,
      'foto_url': 'https://res.cloudinary.com/demo/image/upload/v1/a.jpg',
    });
    expect(m.nombre, 'Firulais');
    expect(m.peso, 12.5);
    expect(m.toMap()['fecha_nacimiento'], '2023-05-10');
    expect(m.toMap().containsKey('user_id'), isFalse);
    expect(Mascota.fromMap(m.toCache()).fotoUrl, m.fotoUrl);
    expect(
      const Mascota(nombre: 'Michi', especie: 'Gato', raza: '').toMap()['raza'],
      isNull,
    );
  });

  test('Vacuna detecta la próxima dosis vencida', () {
    final v = Vacuna(
      mascotaId: 'abc',
      nombre: 'Rabia',
      tipo: 'vacuna',
      fechaAplicada: DateTime(2024, 1, 1),
      proximaDosis: DateTime(2025, 1, 1),
    );
    expect(v.vencida, isTrue);
    expect(v.toMap()['proxima_dosis'], '2025-01-01');
    expect(v.tipoTexto, 'Vacuna');
  });

  test('Perfil interpreta el rol y oculta campos vacíos', () {
    final vet = Perfil.fromMap({
      'id': 'v1',
      'nombre': 'Dra. Ana',
      'rol': 'veterinario',
      'clinica': 'Patitas',
      'latitud': 19.4,
      'longitud': -99.1,
    });
    expect(vet.esVeterinario, isTrue);
    expect(vet.tieneUbicacion, isTrue);
    expect(vet.nombreConClinica, 'Dra. Ana · Patitas');
    expect(vet.copyWith(telefono: ' ').toMap()['telefono'], isNull);
    expect(vet.toMap().containsKey('rol'), isFalse);

    final dueno = Perfil.fromMap({'id': 'd1', 'nombre': 'Luis', 'rol': 'x'});
    expect(dueno.rol, Rol.dueno);
    expect(dueno.tieneUbicacion, isFalse);
  });

  test('Cita lee los datos relacionados y separa estados activos', () {
    final c = Cita.fromMap({
      'id': 'c1',
      'mascota_id': 'm1',
      'veterinario_id': 'v1',
      'dueno_id': 'd1',
      'fecha': '2030-01-15T15:30:00Z',
      'motivo': 'Vacuna anual',
      'estado': 'confirmada',
      'notas': null,
      'mascotas': {'nombre': 'Firulais', 'especie': 'Perro'},
      'veterinario': {'nombre': 'Dra. Ana', 'clinica': 'Patitas'},
      'dueno': {'nombre': 'Luis'},
    });
    expect(c.mascotaNombre, 'Firulais');
    expect(c.veterinarioNombre, 'Dra. Ana · Patitas');
    expect(c.duenoNombre, 'Luis');
    expect(c.estado.activa, isTrue);
    expect(EstadoCita.completada.activa, isFalse);
    expect(c.pasada, isFalse);
    expect(c.toMap()['fecha'], '2030-01-15T15:30:00.000Z');
  });

  test('Miniatura de Cloudinary agrega la transformación', () {
    expect(
      ImagenRepository.miniatura(
        'https://res.cloudinary.com/demo/image/upload/v1/a.jpg',
        tamano: 100,
      ),
      'https://res.cloudinary.com/demo/image/upload/c_fill,w_100,h_100,q_auto,f_auto/v1/a.jpg',
    );
  });
}
