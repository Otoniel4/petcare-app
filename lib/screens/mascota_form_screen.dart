import 'package:material_ui/material_ui.dart';

import '../models/mascota.dart';
import '../services/mascota_service.dart';
import '../utils/formato.dart';
import '../utils/validators.dart';

/// Formulario para agregar una mascota nueva o editar una existente.
class MascotaFormScreen extends StatefulWidget {
  const MascotaFormScreen({super.key, this.mascota});

  final Mascota? mascota;

  @override
  State<MascotaFormScreen> createState() => _MascotaFormScreenState();
}

class _MascotaFormScreenState extends State<MascotaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _servicio = MascotaService();
  late final TextEditingController _nombre;
  late final TextEditingController _raza;
  late final TextEditingController _peso;
  late String _especie;
  DateTime? _nacimiento;
  bool _guardando = false;

  bool get _editando => widget.mascota != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mascota;
    _nombre = TextEditingController(text: m?.nombre ?? '');
    _raza = TextEditingController(text: m?.raza ?? '');
    _peso = TextEditingController(text: m?.peso?.toString() ?? '');
    _especie = m?.especie ?? especies.first;
    _nacimiento = m?.fechaNacimiento;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _raza.dispose();
    _peso.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _nacimiento ?? hoy,
      firstDate: DateTime(hoy.year - 30),
      lastDate: hoy,
    );
    if (fecha != null) setState(() => _nacimiento = fecha);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    final mascota = Mascota(
      id: widget.mascota?.id,
      nombre: _nombre.text.trim(),
      especie: _especie,
      raza: _raza.text.trim(),
      fechaNacimiento: _nacimiento,
      peso: double.tryParse(_peso.text.replaceAll(',', '.')),
    );
    try {
      if (_editando) {
        await _servicio.actualizarMascota(mascota);
      } else {
        await _servicio.crearMascota(mascota);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar mascota' : 'Nueva mascota'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                border: OutlineInputBorder(),
              ),
              validator: (v) => Validators.requerido(v, 'el nombre'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _especie,
              decoration: const InputDecoration(
                labelText: 'Especie *',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final e in especies)
                  DropdownMenuItem(value: e, child: Text(e)),
              ],
              onChanged: (v) => setState(() => _especie = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _raza,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Raza',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _elegirFecha,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha de nacimiento',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _nacimiento == null
                      ? 'Seleccionar'
                      : formatoFecha(_nacimiento!),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _peso,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Peso (kg)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                return double.tryParse(v.replaceAll(',', '.')) == null
                    ? 'Número no válido'
                    : null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.save),
              label: Text(_guardando ? 'Guardando...' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
