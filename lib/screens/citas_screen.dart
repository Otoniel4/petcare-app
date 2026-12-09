import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cita.dart';
import '../repositories/cita_repository.dart';
import '../router.dart';
import '../viewmodels/citas_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/cita_tile.dart';
import '../widgets/comunes.dart';

/// Citas del usuario.
/// - Dueño: "Mis citas", las que su veterinario agendó (solo consulta).
/// - Veterinario: "Agenda", su pantalla de inicio, con botón para agendar.
class CitasScreen extends StatelessWidget {
  const CitasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rol = context.read<SesionViewModel>().perfil!.rol;
    return ChangeNotifierProvider(
      create: (context) =>
          CitasViewModel(context.read<CitaRepository>(), rol)..cargar(),
      child: const _Citas(),
    );
  }
}

class _Citas extends StatelessWidget {
  const _Citas();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CitasViewModel>();
    final sesion = context.watch<SesionViewModel>();
    final esVet = sesion.esVeterinario;
    final perfil = sesion.perfil!;

    Future<void> abrir(String ruta) async {
      await context.push(ruta);
      vm.cargar();
    }

    Widget lista(List<Cita> citas, String vacio) {
      if (vm.cargando && citas.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (vm.error != null) {
        return ErrorConReintento(mensaje: vm.error!, onReintentar: vm.cargar);
      }
      if (citas.isEmpty) {
        return RefreshIndicator(
          onRefresh: vm.cargar,
          child: ListView(
            children: [
              const SizedBox(height: 80),
              MensajeCentro(icono: Icons.event_available, titulo: vacio),
            ],
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: vm.cargar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            for (final c in citas)
              CitaTile(
                cita: c,
                paraVeterinario: esVet,
                onTap: () => abrir(Rutas.cita(c.id!)),
              ),
          ],
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(esVet ? 'Mi agenda' : 'Mis citas'),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          bottom: TabBar(
            tabs: [
              Tab(text: 'Próximas (${vm.proximas.length})'),
              const Tab(text: 'Historial'),
            ],
          ),
        ),
        body: Column(
          children: [
            if (esVet && !perfil.tieneUbicacion)
              MaterialBanner(
                leading: const Icon(Icons.location_off),
                content: const Text(
                  'Agrega la ubicación de tu clínica para que los dueños '
                  'te encuentren en el mapa.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => context.push(Rutas.ubicacion),
                    child: const Text('Agregar'),
                  ),
                ],
              ),
            Expanded(
              child: TabBarView(
                children: [
                  lista(
                    vm.proximas,
                    esVet
                        ? 'No tienes citas próximas'
                        : 'No tienes citas próximas.\n'
                              'Tu veterinario las agenda por ti.',
                  ),
                  lista(vm.historial, 'Todavía no hay citas pasadas'),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: esVet
            ? FloatingActionButton.extended(
                onPressed: () => abrir(Rutas.nuevaCita()),
                icon: const Icon(Icons.add),
                label: const Text('Nueva cita'),
              )
            : null,
      ),
    );
  }
}
