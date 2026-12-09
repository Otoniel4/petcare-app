import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/mascota.dart';
import '../models/vacuna.dart';
import '../repositories/cita_repository.dart';
import '../repositories/mascota_repository.dart';
import '../router.dart';
import '../utils/formato.dart';
import '../viewmodels/mascota_detalle_viewmodel.dart';
import '../viewmodels/mascotas_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/cita_tile.dart';
import '../widgets/comunes.dart';
import '../widgets/vacuna_form.dart';

/// Expediente de una mascota con vacunas e historial de citas.
/// - Veterinario: registra vacunas y agenda citas; si es el veterinario a
///   cargo, además edita o elimina al paciente.
/// - Dueño: solo consulta el expediente de su mascota.
class MascotaDetailScreen extends StatelessWidget {
  const MascotaDetailScreen({super.key, required this.mascotaId});

  final String mascotaId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => MascotaDetalleViewModel(
      context.read<MascotaRepository>(),
      context.read<CitaRepository>(),
      mascotaId,
    )..cargar(),
    child: const _Detalle(),
  );
}

class _Detalle extends StatelessWidget {
  const _Detalle();

  Future<void> _eliminar(BuildContext context, Mascota m) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar a ${m.nombre}?'),
        content: const Text(
          'También se borrarán sus vacunas y citas registradas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    final error = await context.read<MascotasViewModel>().eliminar(m.id!);
    if (!context.mounted) return;
    if (error != null) {
      mostrarMensaje(context, error);
    } else {
      mostrarMensaje(context, '${m.nombre} fue eliminado');
      context.pop(true);
    }
  }

  Future<void> _registrarVacuna(BuildContext context, String mascotaId) async {
    final vm = context.read<MascotaDetalleViewModel>();
    final vacuna = await pedirVacuna(context, mascotaId);
    if (vacuna == null) return;
    final error = await vm.registrarVacuna(vacuna);
    if (context.mounted) {
      mostrarMensaje(context, error ?? '${vacuna.tipoTexto} registrada');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MascotaDetalleViewModel>();
    final sesion = context.read<SesionViewModel>();
    final esVet = sesion.esVeterinario;
    final miId = sesion.perfil?.id;
    final m = vm.mascota;

    if (m == null) {
      return Scaffold(
        appBar: AppBar(),
        body: vm.cargando
            ? const Center(child: CircularProgressIndicator())
            : ErrorConReintento(
                mensaje: vm.error ?? 'No se encontró la mascota',
                onReintentar: vm.cargar,
              ),
      );
    }

    final aCargo = esVet && m.veterinarioId == miId;

    return Scaffold(
      appBar: AppBar(
        title: Text(m.nombre),
        actions: [
          if (aCargo) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await context.push(Rutas.editarMascota(m.id!));
                vm.cargar();
              },
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _eliminar(context, m),
            ),
          ],
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.cargar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            _Encabezado(mascota: m, mostrarDueno: esVet),
            if (esVet) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await context.push(Rutas.nuevaCita(mascotaId: m.id));
                  vm.cargar();
                },
                icon: const Icon(Icons.event),
                label: const Text('Agendar cita'),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Vacunas y desparasitaciones',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (vm.vacunas.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Todavía no hay vacunas registradas.'),
              ),
            for (final v in vm.vacunas)
              _VacunaTile(
                vacuna: v,
                puedeBorrar: esVet && v.registradaPor == miId,
                registradaPorVet:
                    v.registradaPor != null && v.registradaPor != m.userId,
              ),
            const SizedBox(height: 16),
            Text(
              'Historial de citas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (vm.historial.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Sin citas registradas.'),
              ),
            for (final c in vm.historial)
              CitaTile(
                cita: c,
                paraVeterinario: esVet,
                onTap: () async {
                  await context.push(Rutas.cita(c.id!));
                  vm.cargar();
                },
              ),
          ],
        ),
      ),
      floatingActionButton: esVet
          ? FloatingActionButton.extended(
              onPressed: () => _registrarVacuna(context, m.id!),
              icon: const Icon(Icons.vaccines),
              label: const Text('Registrar vacuna'),
            )
          : null,
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.mascota, required this.mostrarDueno});

  final Mascota mascota;
  final bool mostrarDueno;

  @override
  Widget build(BuildContext context) {
    final m = mascota;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            FotoMascota(especie: m.especie, url: m.fotoUrl, radio: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.nombre, style: Theme.of(context).textTheme.titleLarge),
                  Text([m.especie, if (m.raza != null) m.raza!].join(' · ')),
                  if (m.fechaNacimiento != null)
                    Text(
                      'Nació el ${formatoFecha(m.fechaNacimiento!)} (${m.edad})',
                    ),
                  if (m.peso != null) Text('Peso: ${m.peso} kg'),
                  if (mostrarDueno && (m.duenoNombre?.isNotEmpty ?? false))
                    Text('Dueño: ${m.duenoNombre}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VacunaTile extends StatelessWidget {
  const _VacunaTile({
    required this.vacuna,
    required this.puedeBorrar,
    required this.registradaPorVet,
  });

  final Vacuna vacuna;
  final bool puedeBorrar;
  final bool registradaPorVet;

  @override
  Widget build(BuildContext context) {
    final v = vacuna;
    final colors = Theme.of(context).colorScheme;
    final lineas = [
      '${v.tipoTexto} · aplicada ${formatoFecha(v.fechaAplicada)}',
      if (v.proximaDosis != null)
        'Próxima dosis: ${formatoFecha(v.proximaDosis!)}'
            '${v.vencida ? ' (vencida)' : ''}',
      if (registradaPorVet) 'Registrada por el veterinario',
    ];
    return Card(
      child: ListTile(
        leading: Icon(
          v.tipo == 'vacuna' ? Icons.vaccines : Icons.medication,
          color: v.vencida ? colors.error : colors.primary,
        ),
        title: Text(v.nombre),
        subtitle: Text(lineas.join('\n')),
        isThreeLine: lineas.length > 1,
        trailing: puedeBorrar
            ? IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.close),
                onPressed: () async {
                  final error = await context
                      .read<MascotaDetalleViewModel>()
                      .eliminarVacuna(v);
                  if (error != null && context.mounted) {
                    mostrarMensaje(context, error);
                  }
                },
              )
            : null,
      ),
    );
  }
}
