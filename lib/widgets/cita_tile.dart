import 'package:material_ui/material_ui.dart';

import '../models/cita.dart';
import '../utils/formato.dart';
import 'comunes.dart';

/// Tarjeta de una cita. [paraVeterinario] cambia qué datos se destacan:
/// el veterinario ve mascota y dueño; el dueño ve mascota y veterinario.
class CitaTile extends StatelessWidget {
  const CitaTile({
    super.key,
    required this.cita,
    required this.paraVeterinario,
    this.onTap,
  });

  final Cita cita;
  final bool paraVeterinario;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = cita;
    final otro = paraVeterinario
        ? 'Dueño: ${c.duenoNombre ?? '—'}'
        : (c.veterinarioNombre ?? 'Veterinario');
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colorEstado(c.estado).withValues(alpha: 0.15),
          child: Icon(
            iconoEspecie(c.mascotaEspecie ?? ''),
            color: colorEstado(c.estado),
          ),
        ),
        title: Text('${c.mascotaNombre ?? 'Mascota'} · ${c.motivo}'),
        subtitle: Text('${formatoFechaHora(c.fecha)}\n$otro'),
        isThreeLine: true,
        trailing: Etiqueta(c.estado.texto, color: colorEstado(c.estado)),
      ),
    );
  }
}
