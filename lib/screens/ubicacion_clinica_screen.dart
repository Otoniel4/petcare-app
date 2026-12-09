import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/mapa_base.dart';

/// El veterinario toca el mapa para marcar dónde está su clínica.
class UbicacionClinicaScreen extends StatefulWidget {
  const UbicacionClinicaScreen({super.key});

  @override
  State<UbicacionClinicaScreen> createState() => _UbicacionClinicaScreenState();
}

class _UbicacionClinicaScreenState extends State<UbicacionClinicaScreen> {
  LatLng? _punto;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<SesionViewModel>().perfil!;
    if (p.tieneUbicacion) _punto = LatLng(p.latitud!, p.longitud!);
  }

  Future<void> _guardar() async {
    final sesion = context.read<SesionViewModel>();
    setState(() => _guardando = true);
    final error = await sesion.guardarPerfil(
      sesion.perfil!.copyWith(
        latitud: _punto!.latitude,
        longitud: _punto!.longitude,
      ),
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    mostrarMensaje(context, error ?? 'Ubicación de la clínica guardada');
    if (error == null) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ubicación de mi clínica')),
      body: Stack(
        children: [
          MapaBase(
            centro: _punto ?? centroPorDefecto,
            zoom: _punto == null ? 11 : 15,
            onTap: (p) => setState(() => _punto = p),
            capas: [
              if (_punto != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _punto!,
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: PinMapa(color: colors.error),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.touch_app),
                title: Text(
                  _punto == null
                      ? 'Toca el mapa donde está tu clínica'
                      : 'Lat ${_punto!.latitude.toStringAsFixed(5)}, '
                            'Lng ${_punto!.longitude.toStringAsFixed(5)}',
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _punto == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: const Text('Guardar ubicación'),
            ),
    );
  }
}
