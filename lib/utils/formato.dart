import 'package:material_ui/material_ui.dart';

/// Fecha en formato dd/mm/aaaa.
String formatoFecha(DateTime fecha) =>
    '${fecha.day.toString().padLeft(2, '0')}/'
    '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

IconData iconoEspecie(String especie) {
  switch (especie) {
    case 'Perro':
    case 'Gato':
      return Icons.pets;
    case 'Ave':
      return Icons.flutter_dash;
    default:
      return Icons.cruelty_free;
  }
}

const especies = ['Perro', 'Gato', 'Ave', 'Conejo', 'Otro'];
