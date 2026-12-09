import 'package:material_ui/material_ui.dart';

import '../models/cita.dart';

/// Fecha en formato dd/mm/aaaa.
String formatoFecha(DateTime fecha) =>
    '${fecha.day.toString().padLeft(2, '0')}/'
    '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

/// Fecha y hora en formato dd/mm/aaaa hh:mm.
String formatoFechaHora(DateTime fecha) =>
    '${formatoFecha(fecha)} ${fecha.hour.toString().padLeft(2, '0')}:'
    '${fecha.minute.toString().padLeft(2, '0')}';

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

Color colorEstado(EstadoCita estado) {
  switch (estado) {
    case EstadoCita.pendiente:
      return Colors.orange.shade800;
    case EstadoCita.confirmada:
      return Colors.blue.shade700;
    case EstadoCita.completada:
      return Colors.green.shade700;
    case EstadoCita.cancelada:
      return Colors.grey.shade600;
  }
}

const especies = ['Perro', 'Gato', 'Ave', 'Conejo', 'Otro'];
