import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cita.dart';
import '../repositories/cita_repository.dart';
import '../repositories/mascota_repository.dart';
import '../router.dart';
import '../utils/errores.dart';
import '../utils/formato.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/vacuna_form.dart';

/// Detalle de una cita.
/// - Veterinario: atiende (registra vacunas y notas), completa o cancela.
/// - Dueño: ve el estado y las notas del veterinario, y puede cancelar.
class CitaDetailScreen extends StatefulWidget {
  const CitaDetailScreen({super.key, required this.citaId});

  final String citaId;

  @override
  State<CitaDetailScreen> createState() => _CitaDetailScreenState();
}

class _CitaDetailScreenState extends State<CitaDetailScreen> {
  Cita? _cita;
  String? _error;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _error = null);
    try {
      final c = await context.read<CitaRepository>().obtener(widget.citaId);
      if (mounted) setState(() => _cita = c);
    } catch (e) {
      if (mounted) setState(() => _error = mensajeError(e));
    }
  }

  Future<void> _cambiar(EstadoCita estado, {String? notas}) async {
    setState(() => _ocupado = true);
    try {
      await context.read<CitaRepository>().cambiarEstado(
        _cita!.id!,
        estado,
        notas: notas,
      );
      await _cargar();
      if (mounted) {
        mostrarMensaje(context, 'Cita ${estado.texto.toLowerCase()}');
      }
    } catch (e) {
      if (mounted) mostrarMensaje(context, mensajeError(e));
    }
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _completar() async {
    final notas = TextEditingController(text: _cita!.notas);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completar cita'),
        content: TextField(
          controller: notas,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Diagnóstico / indicaciones',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Completar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _cambiar(EstadoCita.completada, notas: notas.text.trim());
    }
    notas.dispose();
  }

  Future<void> _cancelar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar la cita?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
    if (ok == true) await _cambiar(EstadoCita.cancelada);
  }

  Future<void> _registrarVacuna() async {
    final vacuna = await pedirVacuna(context, _cita!.mascotaId);
    if (vacuna == null || !mounted) return;
    try {
      await context.read<MascotaRepository>().crearVacuna(vacuna);
      if (mounted) mostrarMensaje(context, '${vacuna.tipoTexto} registrada');
    } catch (e) {
      if (mounted) mostrarMensaje(context, mensajeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final esVet = context.read<SesionViewModel>().esVeterinario;
    final c = _cita;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cita')),
        body: _error != null
            ? ErrorConReintento(mensaje: _error!, onReintentar: _cargar)
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de la cita')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(c.motivo, style: texto.titleLarge)),
                      Etiqueta(c.estado.texto, color: colorEstado(c.estado)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Dato(Icons.schedule, formatoFechaHora(c.fecha)),
                  _Dato(
                    iconoEspecie(c.mascotaEspecie ?? ''),
                    'Mascota: ${c.mascotaNombre ?? '—'}',
                  ),
                  if (esVet)
                    _Dato(Icons.person, 'Dueño: ${c.duenoNombre ?? '—'}')
                  else
                    _Dato(
                      Icons.medical_services,
                      'Veterinario: ${c.veterinarioNombre ?? '—'}',
                    ),
                ],
              ),
            ),
          ),
          if (c.notas != null && c.notas!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notes),
                title: const Text('Notas del veterinario'),
                subtitle: Text(c.notas!),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push(Rutas.mascota(c.mascotaId)),
            icon: const Icon(Icons.pets),
            label: Text(
              esVet
                  ? 'Ver expediente de ${c.mascotaNombre ?? 'la mascota'}'
                  : 'Ver a ${c.mascotaNombre ?? 'la mascota'}',
            ),
          ),
          if (_ocupado)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (c.estado.activa) ...[
            const SizedBox(height: 8),
            if (esVet && c.estado == EstadoCita.pendiente)
              FilledButton.icon(
                onPressed: () => _cambiar(EstadoCita.confirmada),
                icon: const Icon(Icons.check),
                label: const Text('Confirmar cita'),
              ),
            if (esVet) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _registrarVacuna,
                icon: const Icon(Icons.vaccines),
                label: const Text('Registrar vacuna aplicada'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _completar,
                icon: const Icon(Icons.task_alt),
                label: const Text('Completar consulta'),
              ),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _cancelar,
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancelar cita'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.icono, this.texto);

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icono, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(texto)),
      ],
    ),
  );
}
