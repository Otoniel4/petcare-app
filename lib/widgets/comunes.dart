import 'package:material_ui/material_ui.dart';

import '../repositories/imagen_repository.dart';
import '../utils/formato.dart';

/// Mensaje centrado para listas vacías o errores, con acción opcional.
class MensajeCentro extends StatelessWidget {
  const MensajeCentro({
    super.key,
    required this.icono,
    required this.titulo,
    this.detalle,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final String? detalle;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 88, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (detalle != null) ...[
              const SizedBox(height: 8),
              Text(detalle!, textAlign: TextAlign.center),
            ],
            if (accion != null) ...[const SizedBox(height: 12), accion!],
          ],
        ),
      ),
    );
  }
}

/// Mensaje de error con botón "Reintentar".
class ErrorConReintento extends StatelessWidget {
  const ErrorConReintento({
    super.key,
    required this.mensaje,
    required this.onReintentar,
  });

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) => MensajeCentro(
    icono: Icons.cloud_off,
    titulo: mensaje,
    accion: FilledButton.tonalIcon(
      onPressed: onReintentar,
      icon: const Icon(Icons.refresh),
      label: const Text('Reintentar'),
    ),
  );
}

/// Foto de la mascota (Cloudinary) o el ícono de su especie si no tiene.
class FotoMascota extends StatelessWidget {
  const FotoMascota({
    super.key,
    required this.especie,
    this.url,
    this.radio = 24,
  });

  final String especie;
  final String? url;
  final double radio;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icono = Icon(iconoEspecie(especie), size: radio);
    if (url == null) {
      return CircleAvatar(
        radius: radio,
        backgroundColor: colors.primaryContainer,
        child: icono,
      );
    }
    return CircleAvatar(
      radius: radio,
      backgroundColor: colors.primaryContainer,
      child: ClipOval(
        child: Image.network(
          ImagenRepository.miniatura(url!, tamano: (radio * 4).round()),
          width: radio * 2,
          height: radio * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => icono,
          loadingBuilder: (context, child, progreso) => progreso == null
              ? child
              : SizedBox(
                  width: radio,
                  height: radio,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
        ),
      ),
    );
  }
}

/// Etiqueta de color para el estado de una cita.
class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      texto,
      style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
    ),
  );
}

void mostrarMensaje(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}
