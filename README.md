# 🐾 PetCare – App para el cuidado de mascotas

Aplicación móvil desarrollada en **Flutter** para que los dueños de mascotas registren a sus animales, lleven el control de vacunas, desparasitaciones y citas veterinarias, y reciban recordatorios para no olvidar ninguna fecha importante.

---

## 1. Tema del proyecto

**Problema:** muchos dueños de mascotas olvidan las fechas de vacunación, desparasitación y controles veterinarios. La información suele estar en una cartilla de papel que se pierde o no se tiene a mano.

**Solución:** PetCare centraliza en el teléfono la información de salud de cada mascota y avisa con notificaciones cuando se acerca una vacuna o una cita.

**Público objetivo:** dueños de perros, gatos y otras mascotas domésticas.

## 2. Definición del MVP (Producto Mínimo Viable)

| # | Funcionalidad | Descripción |
|---|---------------|-------------|
| 1 | Registro de mascotas | Nombre, especie, raza, fecha de nacimiento, peso y foto (opcional). |
| 2 | Lista y detalle | Pantalla de inicio con todas las mascotas y vista de detalle de cada una. |
| 3 | Vacunas y desparasitaciones | Registrar la fecha aplicada y la próxima dosis. |
| 4 | Citas veterinarias | Fecha, hora, motivo, veterinaria y notas. |
| 5 | Recordatorios | Notificaciones locales antes de la próxima vacuna o cita. |
| 6 | Historial | Línea de tiempo con las vacunas y citas pasadas de cada mascota. |
| 7 | Almacenamiento local | Los datos se guardan en el dispositivo (SQLite) y funcionan sin internet. |

**Fuera del alcance del MVP:** cuentas de usuario, sincronización en la nube, compartir el historial con el veterinario y el mapa de veterinarias cercanas.

## 3. Integrantes y roles

Proyecto **individual**.

| Integrante | Roles |
|------------|-------|
| Otoniel Pérez | Líder de proyecto / Product Owner · Diseñador UI/UX · Desarrollador Flutter · Tester · Documentación |

## 4. Herramientas de trabajo

- **Tablero de Trello:** https://trello.com/b/bJXoMYzi/petcare-app-flutter-para-el-cuidado-de-mascotas
- **Repositorio GitHub:** https://github.com/Otoniel4/petcare-app
- **Framework:** Flutter 3.50.1 (Dart 3.14)
- **Base de datos local:** sqflite (planificada)
- **Notificaciones:** flutter_local_notifications (planificada)

## 5. Estructura del proyecto

```
lib/
├── main.dart          # Punto de entrada de la app
├── models/            # Clases de datos: Mascota, Vacuna, Cita
├── providers/         # Manejo de estado
├── screens/           # Pantallas completas (home_screen.dart, ...)
├── services/          # Base de datos local y notificaciones
├── utils/             # Tema, constantes y utilidades
└── widgets/           # Componentes reutilizables
test/                  # Pruebas unitarias y de widgets
```

## 6. Cómo ejecutar

```bash
flutter pub get
flutter run
```

Para ejecutar las pruebas:

```bash
flutter test
```

## 7. Planificación

| Etapa | Contenido |
|-------|-----------|
| Tarea 1 | Tema, MVP, roles, Trello, repositorio y proyecto Flutter creado ✅ |
| Sprint 1 | Wireframes, tema visual, modelos de datos y base de datos local |
| Sprint 2 | Pantallas de mascotas (lista, formulario, detalle) |
| Sprint 3 | Vacunas, citas y recordatorios |
| Sprint 4 | Historial, pruebas, APK y documentación final |
