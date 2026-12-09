import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../router.dart';
import '../utils/validators.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/comunes.dart';

/// Perfil del usuario: nombre (sin números) y rol. El veterinario además
/// edita los datos de su clínica. Si el nombre no es válido, la app trae
/// aquí al usuario hasta que lo corrija.
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _clinica;
  late final TextEditingController _telefono;
  late final TextEditingController _direccion;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<SesionViewModel>().perfil!;
    _nombre = TextEditingController(text: p.nombre);
    _clinica = TextEditingController(text: p.clinica ?? '');
    _telefono = TextEditingController(text: p.telefono ?? '');
    _direccion = TextEditingController(text: p.direccion ?? '');
    // Si el nombre guardado no es válido, mostrar el error desde el inicio.
    if (!p.nombreValido) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _formKey.currentState?.validate(),
      );
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _clinica.dispose();
    _telefono.dispose();
    _direccion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final sesion = context.read<SesionViewModel>();
    final completandoNombre = !sesion.perfil!.nombreValido;
    setState(() => _guardando = true);
    final error = await sesion.guardarPerfil(
      sesion.perfil!.copyWith(
        nombre: _nombre.text.trim(),
        clinica: _clinica.text,
        telefono: _telefono.text,
        direccion: _direccion.text,
      ),
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    mostrarMensaje(context, error ?? 'Perfil actualizado');
    // Al completar el nombre por primera vez, llevar al inicio de su rol.
    if (error == null && completandoNombre) {
      context.go(sesion.esVeterinario ? Rutas.citas : Rutas.mascotas);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    final p = sesion.perfil!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        backgroundColor: colors.primaryContainer,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: sesion.cerrarSesion,
          ),
        ],
      ),
      body: Form(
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
            if (!p.nombreValido) ...[
              Card(
                color: colors.errorContainer,
                child: ListTile(
                  leading: Icon(Icons.badge, color: colors.onErrorContainer),
                  title: const Text('Completa tu nombre'),
                  subtitle: const Text(
                    'Escribe tu nombre real, solo con letras, y guarda para '
                    'continuar. Es el nombre que verá tu veterinario.',
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    p.esVeterinario ? Icons.medical_services : Icons.pets,
                  ),
                ),
                title: Text(
                  p.nombreValido ? p.nombre : 'Sin nombre',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(p.rol.texto),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                border: OutlineInputBorder(),
              ),
              validator: Validators.nombrePersona,
            ),
            if (p.esVeterinario) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _clinica,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la clínica *',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.clinica,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefono,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  hintText: 'Ej. 71234567',
                  prefixText: '+591 ',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.telefono,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _direccion,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(),
                ),
                maxLength: 100,
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(
                    p.tieneUbicacion ? Icons.location_on : Icons.location_off,
                    color: p.tieneUbicacion ? colors.primary : colors.error,
                  ),
                  title: const Text('Ubicación en el mapa'),
                  subtitle: Text(
                    p.tieneUbicacion
                        ? '${p.latitud!.toStringAsFixed(5)}, ${p.longitud!.toStringAsFixed(5)}'
                        : 'Sin ubicación: los dueños no te verán en el mapa',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Rutas.ubicacion),
                ),
              ),
            ],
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
              label: const Text('Guardar cambios'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: sesion.cerrarSesion,
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
