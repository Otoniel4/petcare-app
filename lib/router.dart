import 'package:go_router/go_router.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/cargando_screen.dart';
import 'screens/cita_detail_screen.dart';
import 'screens/cita_form_screen.dart';
import 'screens/citas_screen.dart';
import 'screens/inicio_shell.dart';
import 'screens/mapa_screen.dart';
import 'screens/mascota_detail_screen.dart';
import 'screens/mascota_form_screen.dart';
import 'screens/mascotas_screen.dart';
import 'screens/perfil_screen.dart';
import 'screens/ubicacion_clinica_screen.dart';
import 'viewmodels/sesion_viewmodel.dart';

/// Rutas de la app (go_router).
///
/// - Sin sesión solo se puede ver /login y /registro.
/// - El dueño empieza en /mascotas; el veterinario en /citas (su agenda).
/// - Registrar o editar pacientes y agendar citas es solo del veterinario;
///   el mapa de veterinarias es solo del dueño.
/// - Si el nombre del perfil no es válido (vacío o con números), se pide
///   completarlo en /perfil antes de usar la app.
class Rutas {
  Rutas._();

  static const login = '/login';
  static const registro = '/registro';
  static const cargando = '/cargando';
  static const mascotas = '/mascotas';
  static const nuevaMascota = '/mascotas/nueva';
  static String mascota(String id) => '/mascotas/$id';
  static String editarMascota(String id) => '/mascotas/$id/editar';
  static const citas = '/citas';
  static String cita(String id) => '/citas/$id';
  static String nuevaCita({String? mascotaId}) => Uri(
    path: '/citas/nueva',
    queryParameters: {'mascota': ?mascotaId},
  ).toString();
  static const mapa = '/mapa';
  static const perfil = '/perfil';
  static const ubicacion = '/perfil/ubicacion';
}

GoRouter crearRouter(SesionViewModel sesion) => GoRouter(
  initialLocation: Rutas.login,
  refreshListenable: sesion,
  redirect: (context, state) {
    final loc = state.matchedLocation;
    final enAuth = loc == Rutas.login || loc == Rutas.registro;

    switch (sesion.estado) {
      case EstadoSesion.sinSesion:
        return enAuth ? null : Rutas.login;
      case EstadoSesion.cargando:
      case EstadoSesion.error:
        return loc == Rutas.cargando ? null : Rutas.cargando;
      case EstadoSesion.lista:
        break;
    }

    final esVet = sesion.esVeterinario;
    final inicio = esVet ? Rutas.citas : Rutas.mascotas;
    if (enAuth || loc == Rutas.cargando) return inicio;

    // Primero hay que tener un nombre válido.
    if (!(sesion.perfil?.nombreValido ?? true)) {
      return loc == Rutas.perfil ? null : Rutas.perfil;
    }

    // Pantallas solo para veterinarios.
    final soloVet =
        loc == Rutas.nuevaMascota ||
        loc.endsWith('/editar') ||
        loc == '/citas/nueva' ||
        loc == Rutas.ubicacion;
    if (!esVet && soloVet) return inicio;
    // Pantallas solo para dueños.
    if (esVet && loc == Rutas.mapa) return inicio;
    return null;
  },
  routes: [
    GoRoute(path: Rutas.login, builder: (_, _) => const LoginScreen()),
    GoRoute(path: Rutas.registro, builder: (_, _) => const RegisterScreen()),
    GoRoute(path: Rutas.cargando, builder: (_, _) => const CargandoScreen()),
    ShellRoute(
      builder: (context, state, child) =>
          InicioShell(ubicacion: state.matchedLocation, child: child),
      routes: [
        GoRoute(
          path: Rutas.mascotas,
          builder: (_, _) => const MascotasScreen(),
        ),
        GoRoute(path: Rutas.citas, builder: (_, _) => const CitasScreen()),
        GoRoute(path: Rutas.mapa, builder: (_, _) => const MapaScreen()),
        GoRoute(path: Rutas.perfil, builder: (_, _) => const PerfilScreen()),
      ],
    ),
    GoRoute(
      path: Rutas.nuevaMascota,
      builder: (_, _) => const MascotaFormScreen(),
    ),
    GoRoute(
      path: '/mascotas/:id',
      builder: (_, state) =>
          MascotaDetailScreen(mascotaId: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'editar',
          builder: (_, state) =>
              MascotaFormScreen(mascotaId: state.pathParameters['id']),
        ),
      ],
    ),
    GoRoute(
      path: '/citas/nueva',
      builder: (_, state) =>
          CitaFormScreen(mascotaId: state.uri.queryParameters['mascota']),
    ),
    GoRoute(
      path: '/citas/:id',
      builder: (_, state) =>
          CitaDetailScreen(citaId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: Rutas.ubicacion,
      builder: (_, _) => const UbicacionClinicaScreen(),
    ),
  ],
);
