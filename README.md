# TaskFlow

Aplicación Flutter para organizar tareas académicas.

**Problema:** necesito organizar actividades académicas y saber cuáles faltan.
**Usuario objetivo:** estudiante que planifica entregas semanales.

## Requisitos

- Flutter SDK (canal estable) y Dart.
- Android SDK y un emulador o teléfono con depuración USB (para Android), o
  Google Chrome (para ejecutar en web con `flutter run -d chrome`).
- Conexión a internet (la lista se consulta a JSONPlaceholder).

## Instalación

```bash
git clone https://github.com/JosueLopez1234/flutter.git
cd flutter
flutter pub get
flutter run
```

Para ejecutar en el navegador: `flutter run -d chrome`.

## Arquitectura

View → ViewModel → Repository → TaskApiService → API.

- `lib/main.dart`: punto de entrada.
- `lib/app/taskflow_app.dart`: rutas (`/`, `/new`, `/task/:id`, `/settings`) y tema.
- `lib/core/`: tema, `TaskFailure`, `user_preferences.dart` y `settings_screen.dart`.
- `lib/features/tasks/domain/`: modelo `Task`.
- `lib/features/tasks/data/`: `TaskApiService` (Dio) y `RemoteTaskRepository`.
- `lib/features/tasks/presentation/`: pantallas, `TasksViewModel` y `TaskSearchControls`.
- `test/`: pruebas con `FakeTaskRepository`.

## Alcance de TaskFlow

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas
- Lista: tarjetas de tareas, búsqueda, filtro y acción para crear.
- Detalle: información completa y acciones de editar o eliminar.
- Formulario: campos de título, descripción, prioridad y fecha límite.
- Configuración: nombre del usuario.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API inicial
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

La API concreta se eligió después (JSONPlaceholder). Estas rutas eran
requisitos iniciales.

## API y limitaciones

- URL exacta: `https://jsonplaceholder.typicode.com/todos?userId=1`
- Método: GET
- Parámetro `userId`: filtra las tareas de un usuario (valor elegido: 1).
- Campos que llegan de la API: `userId`, `id`, `title` y `completed`
  (en el modelo `completed` se guarda como `isCompleted`).
- Valores que TaskFlow completa por defecto: `description`
  ("Sin descripción (API)") y `priority` ("Sin prioridad (API)"),
  porque la API no los entrega.

Limitaciones conocidas:

- JSONPlaceholder **simula** POST, PATCH y DELETE: responde como si guardara,
  pero no persiste nada. Al actualizar la lista o reiniciar la app, vuelven los
  datos originales.
- Las tareas creadas reciben el id 201 y no existen en el servidor, por lo que
  editarlas o eliminarlas en la API puede devolver error.
- Marcar una tarea como completada o pendiente es un cambio local en memoria.
- El nombre del usuario es una preferencia local, no una sesión autenticada.

## Estados de la lista de tareas

La pantalla de tareas distingue cuatro estados: carga, éxito, vacío y error.

- **Carga:** se muestra un indicador de progreso mientras llega la respuesta.
- **Éxito:** con internet, la API devuelve las tareas y se dibuja una tarjeta por cada una.
- **Vacío:** se cambió temporalmente `userId` a `999` en `TaskApiService`; la API
  responde una lista vacía y aparece "Todavía no hay tareas para mostrar" con el
  botón Actualizar. Después se restauró `userId = 1`.
- **Error:** se simuló la falta de conexión y se pulsó Actualizar; aparece un
  mensaje con el botón Reintentar. Al restaurar la conexión y pulsar Reintentar,
  la lista vuelve sin reiniciar la app.

## Formulario de tareas

La pantalla "Nueva tarea" valida el título (obligatorio, mínimo 3 caracteres),
permite escribir una descripción, elegir la prioridad (Alta, Media o Baja) y
una fecha límite opcional con `showDatePicker`. Cancelar vuelve a la lista sin
mensaje.

## CRUD con JSONPlaceholder (sesión 10)

TaskFlow implementa POST (crear), PATCH (editar título) y DELETE (eliminar).
JSONPlaceholder solo SIMULA las escrituras: no persiste nada. Al actualizar la
lista o reiniciar la app, vuelven los datos originales.

## Manejo de errores (sesión 11)

El Repository traduce los errores de `DioException` a un `TaskFailure` con un
mensaje comprensible; la pantalla nunca muestra el error técnico.

- Sin internet: "Revisa tu conexión a internet."
- Espera agotada: "El servidor tardó demasiado."
- Respuesta HTTP de error (por ejemplo una ruta inexistente):
  "La API respondió con HTTP 404."
- Datos inesperados: "La API devolvió datos inesperados."
- Cualquier otro fallo: "Ocurrió un problema inesperado."

Mientras se crea, edita o elimina una tarea, la bandera `isSaving` deshabilita
Guardar para evitar envíos duplicados. La lista ofrece Reintentar tras un error.

## Preferencias locales (sesión 13)

TaskFlow guarda el nombre del usuario con `shared_preferences`
(`SharedPreferencesAsync`) bajo la clave `user_name`. Es una **preferencia
local del dispositivo y no una sesión autenticada**: no hay inicio de sesión,
tokens ni contraseñas. Si no hay nombre guardado, se muestra "Estudiante".

Se accede desde el ícono de configuración de la lista (ruta `/settings`).

## Búsqueda y filtros (sesión 14)

La lista permite buscar por título (sin distinguir mayúsculas), filtrar con
"Solo pendientes" y combinar ambas opciones. El botón "Limpiar filtros" borra
el texto y restablece el filtro. Si no hay coincidencias se muestra
"No hay resultados para estos filtros."

- Los filtros solo cambian lo que se muestra (`visibleTasks`); la lista
  original del ViewModel no se modifica.
- Accesibilidad: los botones de ícono tienen `tooltip` y el estado de una tarea
  se indica con ícono, no solo con color.

## Pruebas

```bash
dart format lib test
flutter analyze
flutter test
```

`flutter test` ejecuta 7 pruebas sin conexión: usan `FakeTaskRepository` en
lugar de JSONPlaceholder. Cubren la conversión de JSON a `Task`, el estado del
ViewModel (vacío y error), la validación del formulario y el estado vacío de la
lista.

`flutter analyze` reporta 9 avisos de tipo `info` por la deprecación de
`package:flutter/material.dart` en SDK recientes; no son errores y no afectan
la compilación ni las pruebas.

## Lista de verificación

```text
[x] La app inicia y consulta la API
[x] Lista y detalle muestran la tarea correcta
[x] Crear, editar y eliminar muestran éxito o error
[x] Reintentar recupera una carga fallida
[x] Filtros y preferencias funcionan
[x] flutter analyze y flutter test terminan bien
```

## Capturas

### Lista
![Lista de tareas](docs/lista.png)

### Detalle
![Detalle de una tarea](docs/detalles.png)

### Formulario
![Formulario de nueva tarea](docs/formulario.png)

### Manejo de errores (sin conexión)
![Error sin conexión](docs/sin_conexion.png)

### Búsqueda y filtros
![Filtros activos](docs/filtros_activos.png)
![Filtros limpiados](docs/filtros_limpiados.png)

### Preferencias (antes y después de reiniciar)
![Antes de reiniciar](docs/antes_reinicio.png)
![Después de reiniciar](docs/despues_reinicio.png)

### Pruebas
![Resultado de flutter test](docs/flutter_test.png)

### Evidencia

Error HTTP (ruta inexistente):

![Error HTTP 404](docs/error_http.png)

Recuperación tras restaurar la ruta y pulsar Reintentar:

![Recuperación](docs/recuperacion.png)