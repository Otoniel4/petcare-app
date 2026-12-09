import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/perfil.dart';
import '../repositories/local_db.dart';
import '../repositories/perfil_repository.dart';
import '../router.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../viewmodels/veterinarios_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/mapa_base.dart';

/// Mapa (OSM) con las clínicas de los veterinarios registrados.
/// Al tocar un marcador el dueño puede marcarlo como favorito (SQLite)
/// o agendar una cita con él.
class MapaScreen extends StatelessWidget {
  const MapaScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => VeterinariosViewModel(
      context.read<PerfilRepository>(),
      context.read<LocalDb>(),
      context.read<SesionViewModel>().perfil!.id,
    )..cargar(),
    child: const _Mapa(),
  );
}

class _Mapa extends StatelessWidget {
  const _Mapa();

  void _mostrarVeterinario(BuildContext context, Perfil vet) {
    final vm = context.read<VeterinariosViewModel>();
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: vm,
        child: _FichaVeterinario(vet: vet),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VeterinariosViewModel>();
    final colors = Theme.of(context).colorScheme;
    final conUbicacion = vm.conUbicacion;

    Widget cuerpo;
    if (vm.cargando && conUbicacion.isEmpty) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      cuerpo = ErrorConReintento(mensaje: vm.error!, onReintentar: vm.cargar);
    } else {
      final centro = conUbicacion.isEmpty
          ? centroPorDefecto
          : LatLng(
              conUbicacion.map((v) => v.latitud!).reduce((a, b) => a + b) /
                  conUbicacion.length,
              conUbicacion.map((v) => v.longitud!).reduce((a, b) => a + b) /
                  conUbicacion.length,
            );
      cuerpo = Stack(
        children: [
          MapaBase(
            centro: centro,
            capas: [
              MarkerLayer(
                markers: [
                  for (final v in conUbicacion)
                    Marker(
                      point: LatLng(v.latitud!, v.longitud!),
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _mostrarVeterinario(context, v),
                        child: PinMapa(
                          color: vm.esFavorito(v.id)
                              ? Colors.amber.shade700
                              : colors.primary,
                          icono: vm.esFavorito(v.id)
                              ? Icons.stars
                              : Icons.local_hospital,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (conUbicacion.isEmpty)
            const Positioned(
              left: 16,
              right: 16,
              top: 16,
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Aún no hay clínicas en el mapa'),
                  subtitle: Text(
                    'Aparecen cuando un veterinario guarda su ubicación.',
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Veterinarias'),
        backgroundColor: colors.primaryContainer,
        actions: [
          IconButton(
            tooltip: 'Lista de veterinarios',
            icon: const Icon(Icons.list),
            onPressed: vm.veterinarios.isEmpty
                ? null
                : () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => ChangeNotifierProvider.value(
                      value: vm,
                      child: _ListaVeterinarios(
                        onElegir: (v) {
                          Navigator.pop(context);
                          _mostrarVeterinario(context, v);
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: cuerpo,
    );
  }
}

class _ListaVeterinarios extends StatelessWidget {
  const _ListaVeterinarios({required this.onElegir});

  final void Function(Perfil) onElegir;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VeterinariosViewModel>();
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final v in vm.veterinarios)
            ListTile(
              leading: Icon(
                vm.esFavorito(v.id) ? Icons.star : Icons.medical_services,
                color: vm.esFavorito(v.id) ? Colors.amber.shade700 : null,
              ),
              title: Text(v.nombreConClinica),
              subtitle: Text(
                v.tieneUbicacion
                    ? (v.direccion ?? '')
                    : 'Sin ubicación en el mapa',
              ),
              onTap: () => onElegir(v),
            ),
        ],
      ),
    );
  }
}

class _FichaVeterinario extends StatelessWidget {
  const _FichaVeterinario({required this.vet});

  final Perfil vet;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VeterinariosViewModel>();
    final favorito = vm.esFavorito(vet.id);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.local_hospital, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vet.clinica?.isNotEmpty == true
                            ? vet.clinica!
                            : 'Clínica veterinaria',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(vet.nombre),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: favorito
                      ? 'Quitar de favoritos'
                      : 'Agregar a favoritos',
                  icon: Icon(
                    favorito ? Icons.star : Icons.star_border,
                    color: favorito ? Colors.amber.shade700 : null,
                  ),
                  onPressed: () async {
                    final ahora = await vm.alternarFavorito(vet.id);
                    if (context.mounted) {
                      mostrarMensaje(
                        context,
                        ahora
                            ? 'Guardado en favoritos (en tu teléfono)'
                            : 'Quitado de favoritos',
                      );
                    }
                  },
                ),
              ],
            ),
            if (vet.direccion != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.place, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(vet.direccion!)),
                ],
              ),
            ],
            if (vet.telefono != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.phone, size: 18),
                  const SizedBox(width: 6),
                  Text(vet.telefono!),
                ],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                context.push(Rutas.nuevaCita(veterinarioId: vet.id));
              },
              icon: const Icon(Icons.event),
              label: const Text('Agendar cita aquí'),
            ),
          ],
        ),
      ),
    );
  }
}
