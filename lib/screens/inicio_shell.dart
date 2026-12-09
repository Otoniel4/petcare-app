import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../router.dart';
import '../viewmodels/sesion_viewmodel.dart';

/// Estructura común con la barra de navegación inferior.
/// Las pestañas cambian según el rol del usuario.
class InicioShell extends StatelessWidget {
  const InicioShell({super.key, required this.ubicacion, required this.child});

  final String ubicacion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final esVet = context.select<SesionViewModel, bool>((s) => s.esVeterinario);

    final pestanas = esVet
        ? const [
            (Rutas.citas, Icons.calendar_month, 'Agenda'),
            (Rutas.mascotas, Icons.pets, 'Pacientes'),
            (Rutas.perfil, Icons.person, 'Perfil'),
          ]
        : const [
            (Rutas.mascotas, Icons.pets, 'Mascotas'),
            (Rutas.citas, Icons.event, 'Citas'),
            (Rutas.mapa, Icons.map, 'Veterinarias'),
            (Rutas.perfil, Icons.person, 'Perfil'),
          ];
    final indice = pestanas.indexWhere((p) => p.$1 == ubicacion);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: indice < 0 ? 0 : indice,
        onDestinationSelected: (i) => context.go(pestanas[i].$1),
        destinations: [
          for (final p in pestanas)
            NavigationDestination(icon: Icon(p.$2), label: p.$3),
        ],
      ),
    );
  }
}
