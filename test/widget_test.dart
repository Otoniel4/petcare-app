import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:petcare_app/main.dart';

void main() {
  testWidgets('La pantalla de inicio muestra PetCare y el estado vacío', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PetCareApp());

    expect(find.text('PetCare'), findsOneWidget);
    expect(find.text('Aún no tienes mascotas registradas'), findsOneWidget);
    expect(find.byIcon(Icons.pets), findsOneWidget);

    await tester.tap(find.text('Agregar mascota'));
    await tester.pump();

    expect(find.text('Próximamente: registrar mascota'), findsOneWidget);
  });
}
