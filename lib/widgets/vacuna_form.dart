import 'package:material_ui/material_ui.dart';

import '../models/vacuna.dart';
import '../utils/formato.dart';
import '../utils/validators.dart';

/// Abre la hoja inferior para registrar una vacuna y devuelve la vacuna
/// (sin guardar) o null si se canceló.
Future<Vacuna?> pedirVacuna(BuildContext context, String mascotaId) =>
    showModalBottomSheet<Vacuna>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VacunaForm(mascotaId: mascotaId),
    );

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
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).viewPadding.bottom +
            16,
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                if (f != null) {
                  setState(() {
                    _aplicada = f;
                    if (_proxima != null && _proxima!.isBefore(f)) {
                      _proxima = null;
                    }
                  });
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Próxima dosis (opcional)'),
              subtitle: Text(
                _proxima == null ? 'Sin fecha' : formatoFecha(_proxima!),
              ),
              trailing: _proxima == null
                  ? null
                  : IconButton(
                      tooltip: 'Quitar fecha',
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _proxima = null),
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
