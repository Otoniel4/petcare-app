import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cita.dart';
import '../repositories/cita_repository.dart';
import '../repositories/local_db.dart';
import '../repositories/perfil_repository.dart';
import '../utils/errores.dart';
import '../utils/formato.dart';
import '../utils/validators.dart';
import '../viewmodels/mascotas_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../viewmodels/veterinarios_viewmodel.dart';
import '../widgets/comunes.dart';

/// El dueño agenda una cita: elige mascota, veterinario, fecha, hora y motivo.
class CitaFormScreen extends StatelessWidget {
  const CitaFormScreen({super.key, this.mascotaId, this.veterinarioId});

  final String? mascotaId;
  final String? veterinarioId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => VeterinariosViewModel(
      context.read<PerfilRepository>(),
      context.read<LocalDb>(),
      context.read<SesionViewModel>().perfil!.id,
    )..cargar(),
    child: _Formulario(mascotaId: mascotaId, veterinarioId: veterinarioId),
  );
}

class _Formulario extends StatefulWidget {
  const _Formulario({this.mascotaId, this.veterinarioId});

  final String? mascotaId;
  final String? veterinarioId;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  final _formKey = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  String? _mascotaId;
  String? _veterinarioId;
  DateTime? _dia;
  TimeOfDay? _hora;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _mascotaId = widget.mascotaId;
    _veterinarioId = widget.veterinarioId;
    final mascotas = context.read<MascotasViewModel>();
    if (mascotas.mascotas.isEmpty) mascotas.cargar();
  }

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  DateTime? get _fecha => _dia == null || _hora == null
      ? null
      : DateTime(
          _dia!.year,
          _dia!.month,
          _dia!.day,
          _hora!.hour,
          _hora!.minute,
        );

  Future<void> _guardar() async {
    final formValido = _formKey.currentState!.validate();
    final fecha = _fecha;
    if (!formValido) return;
    if (fecha == null) {
      mostrarMensaje(context, 'Elige la fecha y la hora de la cita');
      return;
    }
    if (fecha.isBefore(DateTime.now())) {
      mostrarMensaje(context, 'La cita debe ser en el futuro');
      return;
    }
    setState(() => _guardando = true);
    try {
      await context.read<CitaRepository>().agendar(
        Cita(
          mascotaId: _mascotaId!,
          veterinarioId: _veterinarioId!,
          fecha: fecha,
          motivo: _motivo.text.trim(),
        ),
      );
      if (!mounted) return;
      mostrarMensaje(context, 'Cita agendada. El veterinario la confirmará.');
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarMensaje(context, mensajeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mascotasVm = context.watch<MascotasViewModel>();
    final vets = context.watch<VeterinariosViewModel>();
    final hoy = DateTime.now();

    Widget cuerpo;
    if ((vets.cargando && vets.veterinarios.isEmpty) ||
        (mascotasVm.cargando && mascotasVm.mascotas.isEmpty)) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (vets.error != null) {
      cuerpo = ErrorConReintento(
        mensaje: vets.error!,
        onReintentar: vets.cargar,
      );
    } else if (mascotasVm.mascotas.isEmpty) {
      cuerpo = const MensajeCentro(
        icono: Icons.pets,
        titulo: 'Primero registra una mascota',
      );
    } else if (vets.veterinarios.isEmpty) {
      cuerpo = const MensajeCentro(
        icono: Icons.medical_services,
        titulo: 'Todavía no hay veterinarios registrados',
        detalle: 'Cuando un veterinario cree su cuenta aparecerá aquí.',
      );
    } else {
      // Si la mascota o el veterinario recibidos ya no existen, se ignoran.
      if (_mascotaId != null && mascotasVm.buscar(_mascotaId!) == null) {
        _mascotaId = null;
      }
      if (_veterinarioId != null &&
          !vets.veterinarios.any((v) => v.id == _veterinarioId)) {
        _veterinarioId = null;
      }
      cuerpo = Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _mascotaId,
              decoration: const InputDecoration(
                labelText: 'Mascota *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pets),
              ),
              items: [
                for (final m in mascotasVm.mascotas)
                  DropdownMenuItem(value: m.id, child: Text(m.nombre)),
              ],
              onChanged: (v) => setState(() => _mascotaId = v),
              validator: (v) => v == null ? 'Elige una mascota' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _veterinarioId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Veterinario *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medical_services),
                helperText: 'Tus favoritos (★) aparecen primero',
              ),
              items: [
                for (final v in vets.veterinarios)
                  DropdownMenuItem(
                    value: v.id,
                    child: Text(
                      '${vets.esFavorito(v.id) ? '★ ' : ''}${v.nombreConClinica}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _veterinarioId = v),
              validator: (v) => v == null ? 'Elige un veterinario' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_dia == null ? 'Fecha' : formatoFecha(_dia!)),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _dia ?? hoy.add(const Duration(days: 1)),
                        firstDate: DateTime(hoy.year, hoy.month, hoy.day),
                        lastDate: hoy.add(const Duration(days: 365)),
                      );
                      if (d != null) setState(() => _dia = d);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      _hora == null ? 'Hora' : _hora!.format(context),
                    ),
                    onPressed: () async {
                      final h = await showTimePicker(
                        context: context,
                        initialTime:
                            _hora ?? const TimeOfDay(hour: 10, minute: 0),
                      );
                      if (h != null) setState(() => _hora = h);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _motivo,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Motivo *',
                hintText: 'Ej. Vacuna anual, revisión general',
                border: OutlineInputBorder(),
              ),
              validator: (v) => Validators.requerido(v, 'el motivo'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.event_available),
              label: Text(_guardando ? 'Agendando...' : 'Agendar cita'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Agendar cita')),
      body: cuerpo,
    );
  }
}
