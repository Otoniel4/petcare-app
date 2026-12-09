import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Centro por defecto del mapa cuando aún no hay ubicaciones.
/// (Cochabamba, Bolivia)
const centroPorDefecto = LatLng(-17.3935, -66.1570);

/// Mapa de OpenStreetMap (flutter_map) con la atribución visible.
class MapaBase extends StatelessWidget {
  const MapaBase({
    super.key,
    required this.capas,
    this.centro = centroPorDefecto,
    this.zoom = 12,
    this.controller,
    this.onTap,
  });

  final List<Widget> capas;
  final LatLng centro;
  final double zoom;
  final MapController? controller;
  final void Function(LatLng punto)? onTap;

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: centro,
      initialZoom: zoom,
      onTap: onTap == null ? null : (_, punto) => onTap!(punto),
    ),
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.petcare.petcare_app',
      ),
      ...capas,
      SimpleAttributionLayer(
        builder: (_) => const Text('© OpenStreetMap contributors'),
      ),
    ],
  );
}

/// Pin para un marcador del mapa.
class PinMapa extends StatelessWidget {
  const PinMapa({
    super.key,
    required this.color,
    this.icono = Icons.location_on,
  });

  final Color color;
  final IconData icono;

  @override
  Widget build(BuildContext context) => Icon(
    icono,
    color: color,
    size: 44,
    shadows: const [Shadow(blurRadius: 4, color: Colors.black38)],
  );
}
