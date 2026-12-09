import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:petcare_app/screens/auth/login_screen.dart';
import 'package:petcare_app/utils/validators.dart';

void main() {
  testWidgets('El login valida correo y contraseña vacíos', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('PetCare'), findsOneWidget);
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();

    expect(find.text('Ingresa tu correo'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
  });

  test('Validators', () {
    expect(Validators.correo('ana@correo.com'), isNull);
    expect(Validators.correo('ana@'), 'Correo no válido');
    expect(Validators.contrasena('123'), 'Mínimo 6 caracteres');
    expect(Validators.contrasena('123456'), isNull);
    expect(Validators.peso('abc'), 'Número no válido');
    expect(Validators.peso('-3'), 'Debe estar entre 0 y 200 kg');
    expect(Validators.peso('12,5'), isNull);
    expect(Validators.telefono('71234567'), isNull);
    expect(Validators.telefono('+591 4 4251234'), isNull);
    expect(
      Validators.telefono('55 1234 5678'),
      'Teléfono no válido (8 dígitos, ej. 71234567)',
    );
    expect(Validators.nombrePersona('Otoniel Pérez'), isNull);
    expect(Validators.nombrePersona('otonielalain1234'), isNotNull);
    expect(Validators.nombreMascota('Luna'), isNull);
    expect(Validators.nombreMascota('Luna2'), isNotNull);
  });
}
