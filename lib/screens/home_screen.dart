import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

/// Pantalla de inicio: aquí se mostrará la lista de mascotas registradas.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PetCare'),
        backgroundColor: colors.primaryContainer,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().cerrarSesion(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pets, size: 96, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                'Aún no tienes mascotas registradas',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Agrega tu primera mascota para llevar el control de sus '
                'vacunas y citas veterinarias.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Próximamente: registrar mascota')),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Agregar mascota'),
      ),
    );
  }
}
