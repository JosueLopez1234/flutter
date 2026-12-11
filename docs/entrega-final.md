# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio: https://github.com/JosueLopez1234/flutter
- APK: https://drive.google.com/drive/folders/1FcCk2FynZXHbKPUfga3XFLDu3-X-0KRo?usp=sharing
- Problema que resuelve: Los estudiantes tienen varias actividades académicas
  y pierden el control de cuáles faltan. TaskFlow permite consultar, crear,
  buscar y filtrar tareas para organizar las entregas semanales.
- Usuario objetivo: estudiante que planifica entregas semanales.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

Lista de tareas cargada desde la API, con búsqueda y filtro "Solo pendientes".

![Detalle de una tarea](capturas/02-detalle.png)

Detalle de la tarea elegida al tocar una tarjeta de la lista.

![Formulario y validación](capturas/03-formulario.png)

Formulario de nueva tarea con validación del título.

![Error recuperable y Reintentar](capturas/04-error.png)

Error de la API (HTTP 404) con mensaje comprensible y botón Reintentar,
que recupera la lista al restaurar la causa.

## 3. Cómo funciona

- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API y endpoint utilizado: `https://jsonplaceholder.typicode.com/todos?userId=1`
  (GET para listar; POST, PATCH y DELETE para crear, editar y eliminar).
- Flujo comprobado: listar tareas, abrir el detalle y crear una tarea.
- Pruebas: `flutter analyze` sin errores (9 avisos `info` por la deprecación de
  `package:flutter/material.dart`) y `flutter test` con 7 pruebas aprobadas.
- Limitación conocida: JSONPlaceholder simula las escrituras; las tareas
  creadas, editadas o eliminadas no persisten al actualizar o reiniciar.