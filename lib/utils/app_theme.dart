import 'package:material_ui/material_ui.dart';

/// Tema visual de PetCare. Se ajustará en la tarjeta "Definir tema visual".
class AppTheme {
  AppTheme._();

  static const Color seed = Color(0xFF2A9D8F);

  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed),
    useMaterial3: true,
  );
}
