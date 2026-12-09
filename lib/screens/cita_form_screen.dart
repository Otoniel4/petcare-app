import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cita.dart';
import '../repositories/cita_repository.dart';
import '../utils/errores.dart';
import '../utils/formato.dart';
import '../utils/validators.dart';
import '../viewmodels/mascotas_viewmodel.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';

/// El veterinario agenda una cita para uno de sus pacientes: elige el
/// paciente, la fecha, la hora y el motivo. El dueño la verá en su app.
class CitaFormScreen extends StatefulWidget {
  const CitaFormScreen({super.key, this.mascotaId});

  final String? mascotaId;

  @override
  State<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends State<CitaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  String? _mascotaId;
  DateTime? _dia;
  TimeOfDay? _hora;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _mascotaId = widget.mascotaId;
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
          veterinarioId: context.read<SesionViewModel>().perfil!.id,
          fecha: fecha,
          motivo: _motivo.text.trim(),
        ),
      );
      if (!mounted) return;
      mostrarMensaje(context, 'Cita agendada. El dueño ya puede verla.');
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
    final hoy = DateTime.now();

    Widget cuerpo;
    if (mascotasVm.cargando && mascotasVm.mascotas.isEmpty) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (mascotasVm.error != null && mascotasVm.mascotas.isEmpty) {
      cuerpo = ErrorConReintento(
        mensaje: mascotasVm.error!,
        onReintentar: mascotasVm.cargar,
      );
    } else if (mascotasVm.mascotas.isEmpty) {
      cuerpo = const MensajeCentro(
        icono: Icons.pets,
        titulo: 'Primero registra un paciente',
        detalle: 'Ve a la pestaña Pacientes y registra a la mascota.',
      );
    } else {
      // Si el paciente recibido ya no existe, se ignora.
      if (_mascotaId != null && mascotasVm.buscar(_mascotaId!) == null) {
        _mascotaId = null;
      }
      cuerpo = Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _mascotaId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Paciente *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pets),
              ),
              items: [
                for (final m in mascotasVm.mascotas)
                  DropdownMenuItem(
                    value: m.id,
                    child: Text(
                      (m.duenoNombre?.isNotEmpty ?? false)
                          ? '${m.nombre} · ${m.duenoNombre}'
                          : m.nombre,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _mascotaId = v),
              validator: (v) => v == null ? 'Elige un paciente' : null,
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
                hintText: 'Ej. Vacuna anual, control, desparasitación',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final vacio = Validators.requerido(v, 'el motivo');
                if (vacio != null) return vacio;
                return v!.trim().length < 4 ? 'Describe un poco más' : null;
              },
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
      appBar: AppBar(title: const Text('Nueva cita')),
      body: cuerpo,
    );
  }
}
