import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';

/// Se muestra mientras se carga el perfil (rol) del usuario.
class CargandoScreen extends StatelessWidget {
  const CargandoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    return Scaffold(
      body: sesion.estado == EstadoSesion.error
          ? MensajeCentro(
              icono: Icons.cloud_off,
              titulo: 'No se pudo cargar tu perfil',
              detalle: sesion.error,
              accion: Column(
                children: [
                  FilledButton(
                    onPressed: sesion.cargarPerfil,
                    child: const Text('Reintentar'),
                  ),
                  TextButton(
                    onPressed: sesion.cerrarSesion,
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
