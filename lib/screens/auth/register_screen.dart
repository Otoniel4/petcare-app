import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/perfil.dart';
import '../../utils/validators.dart';
import '../../viewmodels/sesion_viewmodel.dart';
import '../../widgets/comunes.dart';

/// Registro con selección de rol: dueño de mascota o veterinario.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmar = TextEditingController();
  Rol _rol = Rol.dueno;
  bool _cargando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _cargando = true);
    final (error, requiereConfirmacion) = await context
        .read<SesionViewModel>()
        .registrarse(
          correo: _correo.text,
          contrasena: _contrasena.text,
          nombre: _nombre.text,
          rol: _rol,
        );
    if (!mounted) return;
    setState(() => _cargando = false);
    if (error != null) {
      mostrarMensaje(context, error);
    } else if (requiereConfirmacion) {
      mostrarMensaje(
        context,
        'Cuenta creada. Revisa tu correo para confirmarla.',
      );
      context.pop();
    }
    // Si la sesión quedó activa, el router lleva al inicio según el rol.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Soy...', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<Rol>(
                segments: const [
                  ButtonSegment(
                    value: Rol.dueno,
                    icon: Icon(Icons.pets),
                    label: Text('Dueño'),
                  ),
                  ButtonSegment(
                    value: Rol.veterinario,
                    icon: Icon(Icons.medical_services),
                    label: Text('Veterinario'),
                  ),
                ],
                selected: {_rol},
                onSelectionChanged: (s) => setState(() => _rol = s.first),
              ),
              const SizedBox(height: 8),
              Text(
                _rol == Rol.dueno
                    ? 'Registra a tus mascotas, sus vacunas y agenda citas con veterinarios.'
                    : 'Recibe citas, atiende pacientes y registra sus vacunas.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: _rol == Rol.veterinario
                      ? 'Nombre (ej. Dra. Ana López)'
                      : 'Nombre',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => Validators.requerido(v, 'tu nombre'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _correo,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: Validators.correo,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contrasena,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                validator: Validators.contrasena,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmar,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v != _contrasena.text
                    ? 'Las contraseñas no coinciden'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _cargando ? null : _registrar,
                child: _cargando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Registrarme como ${_rol.texto.toLowerCase()}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
