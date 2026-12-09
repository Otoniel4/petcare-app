import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/cloudinary_config.dart';
import '../models/mascota.dart';
import '../repositories/mascota_repository.dart';
import '../utils/errores.dart';
import '../utils/formato.dart';
import '../utils/validators.dart';
import '../viewmodels/mascotas_viewmodel.dart';
import '../widgets/comunes.dart';

/// Formulario del veterinario para registrar un paciente nuevo (asignado a
/// su dueño, que se busca por correo) o editar uno existente.
/// La foto es opcional y se sube a Cloudinary.
class MascotaFormScreen extends StatefulWidget {
  const MascotaFormScreen({super.key, this.mascotaId});

  final String? mascotaId;

  @override
  State<MascotaFormScreen> createState() => _MascotaFormScreenState();
}

class _MascotaFormScreenState extends State<MascotaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _raza = TextEditingController();
  final _peso = TextEditingController();
  final _correoDueno = TextEditingController();
  String _especie = especies.first;
  DateTime? _nacimiento;
  String? _fotoUrl;
  Uint8List? _fotoNueva;
  String? _nombreFoto;
  bool _guardando = false;
  bool _cargando = false;
  String? _errorCarga;

  // Dueño: al crear se busca por correo; al editar solo se muestra.
  ({String id, String nombre})? _dueno;
  String? _duenoActual;
  bool _buscandoDueno = false;
  String? _errorDueno;

  bool get _editando => widget.mascotaId != null;

  @override
  void initState() {
    super.initState();
    if (_editando) _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _errorCarga = null;
    });
    try {
      final m =
          context.read<MascotasViewModel>().buscar(widget.mascotaId!) ??
          await context.read<MascotaRepository>().obtener(widget.mascotaId!);
      _nombre.text = m.nombre;
      _raza.text = m.raza ?? '';
      _peso.text = m.peso?.toString() ?? '';
      _especie = m.especie;
      _nacimiento = m.fechaNacimiento;
      _fotoUrl = m.fotoUrl;
      _duenoActual = m.duenoNombre;
    } catch (e) {
      _errorCarga = mensajeError(e);
    }
    if (mounted) setState(() => _cargando = false);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _raza.dispose();
    _peso.dispose();
    _correoDueno.dispose();
    super.dispose();
  }

  Future<void> _buscarDueno() async {
    final correo = _correoDueno.text.trim();
    final invalido = Validators.correo(correo);
    if (invalido != null) {
      setState(() => _errorDueno = invalido);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _buscandoDueno = true;
      _errorDueno = null;
      _dueno = null;
    });
    try {
      final dueno = await context.read<MascotaRepository>().buscarDueno(correo);
      if (!mounted) return;
      setState(() {
        _dueno = dueno;
        if (dueno == null) {
          _errorDueno =
              'No hay ningún dueño registrado con ese correo. '
              'Pídele que cree su cuenta en PetCare como dueño.';
        }
      });
    } catch (e) {
      if (mounted) setState(() => _errorDueno = mensajeError(e));
    }
    if (mounted) setState(() => _buscandoDueno = false);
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

  Future<void> _elegirFoto() async {
    if (!CloudinaryConfig.configurado) {
      mostrarMensaje(context, 'Cloudinary no está configurado.');
      return;
    }
    final origen = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (origen == null) return;
    try {
      final archivo = await ImagePicker().pickImage(
        source: origen,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (archivo == null) return;
      final bytes = await archivo.readAsBytes();
      setState(() {
        _fotoNueva = bytes;
        _nombreFoto = archivo.name;
      });
    } catch (e) {
      if (mounted) mostrarMensaje(context, 'No se pudo abrir la imagen.');
    }
  }

  Future<void> _guardar() async {
    final formularioOk = _formKey.currentState!.validate();
    if (!_editando && _dueno == null) {
      setState(
        () => _errorDueno ??= 'Busca al dueño por su correo antes de guardar',
      );
      return;
    }
    if (!formularioOk) return;
    setState(() => _guardando = true);
    final error = await context.read<MascotasViewModel>().guardar(
      Mascota(
        id: widget.mascotaId,
        nombre: _nombre.text.trim(),
        especie: _especie,
        raza: _raza.text.trim(),
        fechaNacimiento: _nacimiento,
        peso: double.tryParse(_peso.text.replaceAll(',', '.')),
        fotoUrl: _fotoUrl,
      ),
      duenoId: _dueno?.id,
      foto: _fotoNueva,
      nombreFoto: _nombreFoto,
    );
    if (!mounted) return;
    if (error == null) {
      mostrarMensaje(
        context,
        _editando ? 'Cambios guardados' : 'Paciente registrado',
      );
      context.pop(true);
    } else {
      setState(() => _guardando = false);
      mostrarMensaje(context, error);
    }
  }

  /// Bloque del dueño: buscador por correo (nuevo) o nombre fijo (edición).
  Widget _seccionDueno() {
    final colors = Theme.of(context).colorScheme;
    if (_editando) {
      return Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(
            (_duenoActual?.isNotEmpty ?? false) ? _duenoActual! : 'Sin nombre',
          ),
          subtitle: const Text('Dueño'),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dueño *', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Escribe el correo con el que el dueño se registró en PetCare.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _correoDueno,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _buscarDueno(),
                    onChanged: (_) {
                      if (_dueno != null || _errorDueno != null) {
                        setState(() {
                          _dueno = null;
                          _errorDueno = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Correo del dueño',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: const OutlineInputBorder(),
                      errorText: _errorDueno,
                      errorMaxLines: 3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: IconButton.filledTonal(
                    tooltip: 'Buscar dueño',
                    onPressed: _buscandoDueno ? null : _buscarDueno,
                    icon: _buscandoDueno
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search),
                  ),
                ),
              ],
            ),
            if (_dueno != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.check_circle, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _dueno!.nombre.isEmpty
                          ? 'Dueño encontrado'
                          : 'Dueño: ${_dueno!.nombre}',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget cuerpo;
    if (_cargando) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (_errorCarga != null) {
      cuerpo = ErrorConReintento(mensaje: _errorCarga!, onReintentar: _cargar);
    } else {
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
            Center(
              child: GestureDetector(
                onTap: _guardando ? null : _elegirFoto,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 56,
                      backgroundColor: colors.primaryContainer,
                      backgroundImage: _fotoNueva != null
                          ? MemoryImage(_fotoNueva!)
                          : (_fotoUrl != null ? NetworkImage(_fotoUrl!) : null)
                                as ImageProvider?,
                      child: _fotoNueva == null && _fotoUrl == null
                          ? Icon(iconoEspecie(_especie), size: 48)
                          : null,
                    ),
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: colors.primary,
                      child: Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _fotoNueva != null
                  ? 'La foto se subirá a Cloudinary al guardar'
                  : 'Toca para agregar una foto',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            _seccionDueno(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre de la mascota *',
                border: OutlineInputBorder(),
              ),
              validator: Validators.nombreMascota,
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
              validator: Validators.raza,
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
              validator: Validators.peso,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _guardando
                    ? (_fotoNueva != null ? 'Subiendo foto...' : 'Guardando...')
                    : 'Guardar',
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar paciente' : 'Registrar paciente'),
      ),
      body: cuerpo,
    );
  }
}
