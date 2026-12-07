import 'package:flutter_test/flutter_test.dart';

import 'package:petcare_app/models/mascota.dart';
import 'package:petcare_app/models/vacuna.dart';

void main() {
  test('Mascota se convierte desde y hacia el formato de Supabase', () {
    final m = Mascota.fromMap({
      'id': 'abc',
      'nombre': 'Firulais',
      'especie': 'Perro',
      'raza': 'Labrador',
      'fecha_nacimiento': '2023-05-10',
      'peso': 12.5,
    });
    expect(m.nombre, 'Firulais');
    expect(m.peso, 12.5);
    expect(m.toMap()['fecha_nacimiento'], '2023-05-10');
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
}
