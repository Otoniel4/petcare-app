# 🐾 PetCare – App para el cuidado de mascotas

Aplicación móvil en **Flutter** que conecta a **dueños de mascotas** con su **veterinario**. El veterinario registra a cada paciente y lo asigna a su dueño, lleva sus vacunas, agenda las citas y completa cada consulta con su diagnóstico. El dueño consulta desde su teléfono las mascotas, vacunas y citas, y encuentra clínicas en un mapa de Cochabamba.

- **Tablero de Trello:** https://trello.com/b/bJXoMYzi/petcare-app-flutter-para-el-cuidado-de-mascotas
- **Repositorio:** https://github.com/Otoniel4/petcare-app

## 1. Integrantes

Proyecto **individual**.

| Integrante | Responsabilidad |
|------------|-----------------|
| Otoniel Pérez ([@Otoniel4](https://github.com/Otoniel4)) | Product Owner · UI/UX · Desarrollo Flutter · Base de datos · Pruebas · Documentación |

## 2. Roles de usuario

Al registrarse, cada usuario elige su rol. El rol se guarda en la tabla `perfiles` y no se puede cambiar desde la app (un trigger lo bloquea). El nombre solo admite letras: si un perfil tiene un nombre inválido (vacío o con números), la app pide completarlo antes de continuar.

| Función | Dueño | Veterinario |
|---------|:-----:|:-----------:|
| Registrar pacientes y asignarlos a su dueño (por correo), con foto en Cloudinary | — | ✅ |
| Editar y eliminar pacientes | — | ✅ los que tiene a cargo |
| Ver mascotas, vacunas e historial de citas | ✅ sus mascotas | ✅ sus pacientes |
| Registrar vacunas / desparasitaciones | — | ✅ |
| Agendar citas | — | ✅ |
| Completar citas con diagnóstico | — | ✅ |
| Cancelar citas | ✅ | ✅ |
| Ver clínicas en el mapa (Cochabamba) y marcar favoritas | ✅ | — |
| Datos de la clínica y ubicación en el mapa | — | ✅ |

La seguridad no depende solo de la interfaz: las políticas **RLS** de Supabase impiden que un dueño vea datos de otro dueño, que un dueño cree o modifique mascotas o vacunas, y que un veterinario vea mascotas que no son sus pacientes. Un trigger toma el dueño de la cita desde la mascota y solo permite al dueño cancelarla.

## 3. Recorrido del usuario (MVP)

1. **Dueño:** se registra con rol *Dueño* (nombre y correo). Mientras no tenga mascotas, la app le explica que su veterinario las registra en la consulta.
2. **Veterinario:** se registra con rol *Veterinario* → completa su clínica en *Perfil* y marca la ubicación tocando el mapa.
3. **Veterinario:** en *Pacientes* → *Registrar paciente* → busca al dueño por su correo → llena los datos de la mascota y su foto (Cloudinary).
4. **Veterinario:** agenda una cita para el paciente → en la consulta registra la vacuna aplicada → *Completar consulta* con el diagnóstico.
5. **Dueño:** ve su mascota, la vacuna nueva y la cita *Completada* con las notas del veterinario. En *Veterinarias* encuentra la clínica en el mapa OSM y la marca como favorita (SQLite).

## 4. Requisitos técnicos y dónde están

| Requisito | Implementación |
|-----------|----------------|
| **MVVM** | `lib/screens` (View) → `lib/viewmodels` (ViewModel con `ChangeNotifier` + `provider`) → `lib/repositories` (acceso a Supabase, SQLite y Cloudinary). |
| **Rutas con go_router** | `lib/router.dart`: 12 rutas, `ShellRoute` con barra inferior por rol y `redirect` que protege las pantallas según sesión y rol. |
| **Base en la nube** | Supabase (PostgreSQL): tablas `perfiles`, `mascotas`, `vacunas`, `citas` con RLS. Esquema en `supabase/schema.sql`. |
| **Base local** | SQLite con `sqflite` (`lib/repositories/local_db.dart`): caché de mascotas para verlas sin internet y veterinarios favoritos del dueño. |
| **Autenticación** | Supabase Auth (correo y contraseña). Sin sesión solo se accede a login y registro. |
| **Mapa libre** | `flutter_map` + OpenStreetMap con marcadores de clínicas y atribución visible (`lib/screens/mapa_screen.dart`, `ubicacion_clinica_screen.dart`). |
| **Archivos** | Fotos de mascotas subidas a **Cloudinary** con un *upload preset* sin firma; la app no contiene el API secret (`lib/repositories/imagen_repository.dart`). |
| **Asincronía y errores** | `async/await`, indicadores de carga, validación de formularios (`lib/utils/validators.dart`) y mensajes comprensibles (`lib/utils/errores.dart`). |

## 5. Esquema de datos

**Nube (Supabase)**

| Tabla | Campos principales | Propósito |
|-------|-------------------|-----------|
| `perfiles` | id (= auth.users), nombre, **rol**, clinica, telefono, direccion, latitud, longitud | Rol del usuario y datos de la clínica |
| `mascotas` | id, user_id (dueño), veterinario_id, nombre, especie, raza, fecha_nacimiento, peso, foto_url | Pacientes: los registra el veterinario y pertenecen a un dueño |
| `vacunas` | id, mascota_id, user_id (quién la registró), nombre, tipo, fecha_aplicada, proxima_dosis | Vacunas y desparasitaciones |
| `citas` | id, mascota_id, dueno_id, veterinario_id, fecha, motivo, estado, notas | Citas que agenda el veterinario |

**Local (SQLite en el teléfono)**

| Tabla | Propósito |
|-------|-----------|
| `mascotas_cache` | Última lista de mascotas descargada; se muestra si no hay internet. |
| `veterinarios_favoritos` | Clínicas marcadas con ★ por el dueño; aparecen primero en la lista y resaltadas en el mapa. |

## 6. Estructura del proyecto

```
lib/
├── main.dart              # Inicializa Supabase y SQLite, registra providers
├── router.dart            # go_router: rutas y protección por rol
├── config/                # Supabase y Cloudinary (solo datos públicos)
├── models/                # Mascota, Vacuna, Cita, Perfil (Rol)
├── repositories/          # Supabase, SQLite (local_db) y Cloudinary
├── viewmodels/            # Sesión, mascotas, detalle, citas, veterinarios
├── screens/               # Vistas (auth, mascotas, citas, mapa, perfil)
├── widgets/               # Componentes reutilizables (mapa, tarjetas, formularios)
└── utils/                 # Tema, formatos, validaciones y mensajes de error
supabase/schema.sql        # Tablas, triggers y políticas RLS
test/                      # Pruebas de modelos, validaciones y login
```

## 7. Cómo ejecutar

1. **Supabase:** en el proyecto, abre *SQL Editor* y ejecuta todo `supabase/schema.sql` (se puede ejecutar varias veces).
2. **Cloudinary:** en *Settings → Upload → Upload presets* crea un preset con *Signing mode: Unsigned* (por ejemplo `petcare_unsigned`).
3. Ejecuta la app indicando la nube de Cloudinary:

```bash
flutter pub get
flutter run --dart-define=CLOUDINARY_CLOUD=<tu_cloud_name> --dart-define=CLOUDINARY_PRESET=petcare_unsigned
```

Variables opcionales: `SUPABASE_URL` y `SUPABASE_KEY` (por defecto se usa el proyecto de PetCare; la clave *anon/publishable* es pública por diseño y los datos los protege RLS). **Nunca** se guardan en el repositorio el *service role key* de Supabase ni el *API secret* de Cloudinary.

Pruebas:

```bash
flutter test
```

## 8. Tecnologías

Flutter 3.50 (Dart 3.14) · supabase_flutter · go_router · provider · sqflite · flutter_map + latlong2 (OpenStreetMap) · image_picker · http (Cloudinary).

## 9. Historial de entregas

| Etapa | Contenido |
|-------|-----------|
| Tarea 1 | Tema, MVP, roles, Trello, repositorio y proyecto Flutter creado ✅ |
| Tarea 2 | Autenticación, mascotas y vacunas en Supabase (PR #1 y #2) ✅ |
| Entrega final | Roles dueño/veterinario, citas, MVVM + go_router, SQLite, mapa OSM, fotos en Cloudinary ✅ |
