import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../router.dart';
import '../viewmodels/mascotas_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';

/// Inicio del dueño: lista de sus mascotas guardadas en Supabase
/// (con copia local en SQLite para verlas sin internet).
class MascotasScreen extends StatefulWidget {
  const MascotasScreen({super.key});

  @override
  State<MascotasScreen> createState() => _MascotasScreenState();
}

class _MascotasScreenState extends State<MascotasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<MascotasViewModel>().cargar(),
    );
  }

  Future<void> _abrir(String ruta) async {
    final vm = context.read<MascotasViewModel>();
    await context.push(ruta);
    vm.cargar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MascotasViewModel>();
    final sesion = context.watch<SesionViewModel>();
    final nombre = sesion.perfil?.nombre ?? '';

    Widget cuerpo;
    if (vm.cargando && vm.mascotas.isEmpty) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null && vm.mascotas.isEmpty) {
      cuerpo = ErrorConReintento(mensaje: vm.error!, onReintentar: vm.cargar);
    } else if (vm.mascotas.isEmpty) {
      cuerpo = const MensajeCentro(
        icono: Icons.pets,
        titulo: 'Aún no tienes mascotas registradas',
        detalle:
            'Agrega tu primera mascota para llevar el control de sus '
            'vacunas y agendar citas con un veterinario.',
      );
    } else {
      cuerpo = RefreshIndicator(
        onRefresh: vm.cargar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (vm.desdeCache)
              Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: const ListTile(
                  leading: Icon(Icons.wifi_off),
                  title: Text('Sin conexión'),
                  subtitle: Text(
                    'Mostrando los datos guardados en el teléfono.',
                  ),
                ),
              ),
            for (final m in vm.mascotas)
              Card(
                child: ListTile(
                  leading: FotoMascota(especie: m.especie, url: m.fotoUrl),
                  title: Text(m.nombre),
                  subtitle: Text(
                    [
                      m.especie,
                      if (m.raza != null) m.raza!,
                      if (m.edad != null) m.edad!,
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _abrir(Rutas.mascota(m.id!)),
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis mascotas'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Hola${nombre.isEmpty ? '' : ', $nombre'} · ${sesion.correo}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ),
      body: cuerpo,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(Rutas.nuevaMascota),
        icon: const Icon(Icons.add),
        label: const Text('Agregar mascota'),
      ),
    );
  }
}
