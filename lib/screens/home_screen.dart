import 'package:material_ui/material_ui.dart';

import '../models/mascota.dart';
import '../services/auth_service.dart';
import '../services/mascota_service.dart';
import '../utils/formato.dart';
import 'mascota_detail_screen.dart';
import 'mascota_form_screen.dart';

/// Pantalla de inicio: lista de mascotas del usuario guardadas en Supabase.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _servicio = MascotaService();
  late Future<List<Mascota>> _mascotas;

  @override
  void initState() {
    super.initState();
    _mascotas = _servicio.listarMascotas();
  }

  Future<void> _recargar() async {
    final futuro = _servicio.listarMascotas();
    setState(() {
      _mascotas = futuro;
    });
    await futuro;
  }

  Future<void> _abrir(Widget pantalla) async {
    final cambio = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => pantalla));
    if (cambio == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final correo = AuthService().usuarioActual?.email ?? '';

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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(correo, style: Theme.of(context).textTheme.bodySmall),
          ),
        ),
      ),
      body: FutureBuilder<List<Mascota>>(
        future: _mascotas,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Mensaje(
              icono: Icons.cloud_off,
              titulo: 'No se pudieron cargar tus mascotas',
              detalle: 'Revisa tu conexión e inténtalo de nuevo.',
              accion: TextButton(
                onPressed: _recargar,
                child: const Text('Reintentar'),
              ),
            );
          }
          final mascotas = snapshot.data!;
          if (mascotas.isEmpty) {
            return const _Mensaje(
              icono: Icons.pets,
              titulo: 'Aún no tienes mascotas registradas',
              detalle:
                  'Agrega tu primera mascota para llevar el control de '
                  'sus vacunas y citas veterinarias.',
            );
          }
          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: mascotas.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final m = mascotas[i];
                final detalle = [
                  m.especie,
                  if (m.raza != null) m.raza!,
                  if (m.edad != null) m.edad!,
                ].join(' · ');
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      child: Icon(iconoEspecie(m.especie)),
                    ),
                    title: Text(m.nombre),
                    subtitle: Text(detalle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _abrir(MascotaDetailScreen(mascota: m)),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const MascotaFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Agregar mascota'),
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({
    required this.icono,
    required this.titulo,
    required this.detalle,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 96, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(detalle, textAlign: TextAlign.center),
            if (accion != null) ...[const SizedBox(height: 8), accion!],
          ],
        ),
      ),
    );
  }
}
