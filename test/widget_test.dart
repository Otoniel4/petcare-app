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
  });
}
