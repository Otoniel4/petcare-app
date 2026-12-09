import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'repositories/auth_repository.dart';
import 'repositories/cita_repository.dart';
import 'repositories/imagen_repository.dart';
import 'repositories/local_db.dart';
import 'repositories/mascota_repository.dart';
import 'repositories/perfil_repository.dart';
import 'router.dart';
import 'utils/app_theme.dart';
import 'viewmodels/mascotas_viewmodel.dart';
import 'viewmodels/sesion_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  final localDb = LocalDb();
  await localDb.abrir();
  runApp(PetCareApp(localDb: localDb));
}

class PetCareApp extends StatefulWidget {
  const PetCareApp({super.key, required this.localDb});

  final LocalDb localDb;

  @override
  State<PetCareApp> createState() => _PetCareAppState();
}

class _PetCareAppState extends State<PetCareApp> {
  late final AuthRepository _auth = AuthRepository();
  late final PerfilRepository _perfiles = PerfilRepository();
  late final MascotaRepository _mascotas = MascotaRepository(widget.localDb);
  late final CitaRepository _citas = CitaRepository();
  late final ImagenRepository _imagenes = ImagenRepository();
  late final SesionViewModel _sesion = SesionViewModel(_auth, _perfiles);
  late final GoRouter _router = crearRouter(_sesion);

  @override
  void dispose() {
    _router.dispose();
    _sesion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositorios (acceso a datos)
        Provider.value(value: widget.localDb),
        Provider.value(value: _perfiles),
        Provider.value(value: _mascotas),
        Provider.value(value: _citas),
        Provider.value(value: _imagenes),
        // ViewModels globales
        ChangeNotifierProvider.value(value: _sesion),
        ChangeNotifierProvider(
          create: (_) => MascotasViewModel(_mascotas, _imagenes),
        ),
      ],
      child: MaterialApp.router(
        title: 'PetCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
        // Calendarios, relojes y textos del sistema en español.
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    );
  }
}
