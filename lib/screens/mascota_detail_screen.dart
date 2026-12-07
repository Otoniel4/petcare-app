import 'package:material_ui/material_ui.dart';

import '../models/mascota.dart';
import '../models/vacuna.dart';
import '../services/mascota_service.dart';
import '../utils/formato.dart';
import '../utils/validators.dart';
import 'mascota_form_screen.dart';

/// Detalle de una mascota con su registro de vacunas y desparasitaciones.
class MascotaDetailScreen extends StatefulWidget {
  const MascotaDetailScreen({super.key, required this.mascota});

  final Mascota mascota;

  @override
  State<MascotaDetailScreen> createState() => _MascotaDetailScreenState();
}

class _MascotaDetailScreenState extends State<MascotaDetailScreen> {
  final _servicio = MascotaService();
  late Mascota _mascota;
  late Future<List<Vacuna>> _vacunas;
  bool _huboCambios = false;

  @override
  void initState() {
    super.initState();
    _mascota = widget.mascota;
    _vacunas = _servicio.listarVacunas(_mascota.id!);
  }

  void _recargarVacunas() {
    setState(() {
      _vacunas = _servicio.listarVacunas(_mascota.id!);
    });
  }

  void _mostrar(String mensaje) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensaje)));

  Future<void> _editar() async {
    final cambio = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MascotaFormScreen(mascota: _mascota)),
    );
    if (cambio == true && mounted) {
      // Volvemos a la lista para mostrar los datos actualizados.
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _eliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar a ${_mascota.nombre}?'),
        content: const Text('También se borrarán sus vacunas registradas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await _servicio.eliminarMascota(_mascota.id!);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      _mostrar('No se pudo eliminar. Inténtalo de nuevo.');
    }
  }

  Future<void> _registrarVacuna() async {
    final vacuna = await showModalBottomSheet<Vacuna>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VacunaForm(mascotaId: _mascota.id!),
    );
    if (vacuna == null) return;
    try {
      await _servicio.crearVacuna(vacuna);
      _huboCambios = true;
      _recargarVacunas();
      _mostrar('${vacuna.tipoTexto} registrada');
    } catch (_) {
      _mostrar('No se pudo guardar. Inténtalo de nuevo.');
    }
  }

  Future<void> _eliminarVacuna(Vacuna v) async {
    try {
      await _servicio.eliminarVacuna(v.id!);
      _recargarVacunas();
    } catch (_) {
      _mostrar('No se pudo eliminar. Inténtalo de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _mascota;
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_huboCambios);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(m.nombre),
          actions: [
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: _editar,
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: _eliminar,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: colors.primaryContainer,
                      child: Icon(iconoEspecie(m.especie), size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.nombre,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            [
                              m.especie,
                              if (m.raza != null) m.raza!,
                            ].join(' · '),
                          ),
                          if (m.fechaNacimiento != null)
                            Text(
                              'Nació el ${formatoFecha(m.fechaNacimiento!)}'
                              ' (${m.edad})',
                            ),
                          if (m.peso != null) Text('Peso: ${m.peso} kg'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Vacunas y desparasitaciones',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<Vacuna>>(
              future: _vacunas,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return const Text('No se pudieron cargar las vacunas.');
                }
                final vacunas = snapshot.data!;
                if (vacunas.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Todavía no hay vacunas registradas.'),
                  );
                }
                return Column(
                  children: [
                    for (final v in vacunas)
                      Card(
                        child: ListTile(
                          leading: Icon(
                            v.tipo == 'vacuna'
                                ? Icons.vaccines
                                : Icons.medication,
                            color: colors.primary,
                          ),
                          title: Text(v.nombre),
                          subtitle: Text(
                            '${v.tipoTexto} · aplicada ${formatoFecha(v.fechaAplicada)}'
                            '${v.proximaDosis == null ? '' : '\nPróxima dosis: ${formatoFecha(v.proximaDosis!)}${v.vencida ? ' (vencida)' : ''}'}',
                          ),
                          isThreeLine: v.proximaDosis != null,
                          trailing: IconButton(
                            tooltip: 'Eliminar',
                            icon: const Icon(Icons.close),
                            onPressed: () => _eliminarVacuna(v),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _registrarVacuna,
          icon: const Icon(Icons.vaccines),
          label: const Text('Registrar vacuna'),
        ),
      ),
    );
  }
}

/// Hoja inferior con el formulario de una vacuna nueva.
class _VacunaForm extends StatefulWidget {
  const _VacunaForm({required this.mascotaId});

  final String mascotaId;

  @override
  State<_VacunaForm> createState() => _VacunaFormState();
}

class _VacunaFormState extends State<_VacunaForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  String _tipo = 'vacuna';
  DateTime _aplicada = DateTime.now();
  DateTime? _proxima;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<DateTime?> _fecha(DateTime inicial, DateTime desde, DateTime hasta) =>
      showDatePicker(
        context: context,
        initialDate: inicial,
        firstDate: desde,
        lastDate: hasta,
      );

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Registrar vacuna',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'vacuna', label: Text('Vacuna')),
                ButtonSegment(
                  value: 'desparasitacion',
                  label: Text('Desparasitación'),
                ),
              ],
              selected: {_tipo},
              onSelectionChanged: (s) => setState(() => _tipo = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre (ej. Rabia, Séxtuple) *',
                border: OutlineInputBorder(),
              ),
              validator: (v) => Validators.requerido(v, 'el nombre'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_available),
              title: const Text('Fecha aplicada'),
              subtitle: Text(formatoFecha(_aplicada)),
              onTap: () async {
                final f = await _fecha(_aplicada, DateTime(hoy.year - 30), hoy);
                if (f != null) setState(() => _aplicada = f);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Próxima dosis (opcional)'),
              subtitle: Text(
                _proxima == null ? 'Sin fecha' : formatoFecha(_proxima!),
              ),
              onTap: () async {
                final f = await _fecha(
                  _proxima ?? _aplicada.add(const Duration(days: 365)),
                  _aplicada,
                  DateTime(hoy.year + 5),
                );
                if (f != null) setState(() => _proxima = f);
              },
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.pop(
                  context,
                  Vacuna(
                    mascotaId: widget.mascotaId,
                    nombre: _nombre.text.trim(),
                    tipo: _tipo,
                    fechaAplicada: _aplicada,
                    proximaDosis: _proxima,
                  ),
                );
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
