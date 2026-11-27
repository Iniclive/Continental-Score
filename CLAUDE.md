# Continental Score

Marcador del juego de cartas Continental. Flutter (Android/iOS), Cloud Firestore con autenticación anónima, sin Cloud Functions, y escáner de cartas TFLite en el móvil. Licencia AGPL-3.0.

## Idioma

- **Inglés:** identificadores de código, archivos y carpetas, claves ARB, campos y colecciones de Firestore, nombres de tests, ramas y prefijo de commit (`feat:`, `fix:`…).
- **Español:** todo lo demás: textos de UI (siempre en el ARB), comentarios, descripción de los commits (`feat: añade la pantalla de lobby`), resúmenes de revisión, PR, este archivo y `.claude/`.

## CRÍTICO: antes de implementar

1. Localiza la sección de diseño (DF/DT/DV) que cubre la tarea.
2. Acota: feature, capas y archivos afectados, y qué queda fuera.
3. Presenta un plan y espera OK si la tarea toca más de una feature, `firestore.rules`, `pubspec.yaml`, el cálculo de puntuación, el tema o la navegación.
4. No añadas dependencias que no estén en DT 12 sin preguntar.
5. Si la implementación obliga a cambiar una decisión de diseño, para y usa `design-change`.

## CRÍTICO: verificación tras cada cambio

`/verify`: `dart run build_runner build --delete-conflicting-outputs` → `dart format --output=none --set-exit-if-changed .` → `flutter analyze` → `flutter test`.
Nunca des una tarea por terminada en rojo, ni desactives, saltes o borres tests o lints para ponerla en verde.

## CRÍTICO: bugs

Usa `fix-bug`: reproducir → test que falle → arreglo mínimo → suite completa.

## CRÍTICO: git

- **Sin preguntar:** crear ramas `feature/…` o `fix/…` desde `main`, `git add` y commits **pequeños** en su rama.
- **Con mi OK:** commits normales (con resumen de revisión), `push` y abrir PR a `main`.
- **Nunca:** commit o push a `main`, merge de PR, `push --force`, `reset --hard`, borrar ramas ni reescribir historia.
- **Cambio pequeño:** 3 archivos o menos, unas 50 líneas o menos, y sin tocar `firestore.rules`, `pubspec.yaml`, el cálculo de puntuación, el tema, la navegación, `.claude/` ni `CLAUDE.md`.
- Todo commit pasa por `/commit`.

## Arquitectura

- Clean Architecture por feature: `domain` (Dart puro) / `data` / `presentation`.
- Riverpod con `riverpod_generator`; los providers hacen de inyección de dependencias.
- Modelos inmutables con `freezed`; navegación con `go_router`.
- Errores: `Failure` sealed lanzado por los repositorios; la UI usa `AsyncValue`.
- Detalle en `.claude/context/backend.md`.

## Qué leer según la tarea

| Si la tarea es… | Lee primero |
|---|---|
| Pantalla, widget, tema, textos | `.claude/context/visual-design.md` |
| Dominio, casos de uso, providers, navegación, errores | `.claude/context/backend.md` |
| Firestore, DTO, repositorios, reglas de seguridad | `.claude/context/database.md` |
| Cámara, detector, modelo, carpeta `ml/` | `.claude/context/vision.md` |
| Cualquier test | `.claude/context/testing.md` |

Las reglas de `.claude/rules/` se cargan solas según la ruta y son obligatorias: si una no encaja, pregunta.

## Skills y subagente

- `new-feature`: implementar una funcionalidad completa, capa a capa.
- `new-screen`: pantalla o widget a partir de su maqueta de DV 5.
- `firestore-change`: reglas de seguridad, colecciones, DTO o transacciones.
- `fix-bug`: corregir un error empezando por un test que falle.
- `design-change`: cuando la implementación choca con el diseño.
- `plan-phase`: `/plan-phase <n>`, milestone e issues de una fase de DT 15 (solo manual).
- `verify`: `/verify`, los 4 comandos de verificación.
- `commit`: `/commit`, simplificar, verificar, revisar y hacer commit.
- Subagente `reviewer`: revisa el diff contra las reglas, en solo lectura.

## Entorno

F5 en VS Code ("Continental (emuladores)" o "Continental (Firebase real)"), o `scripts/start.ps1` y `scripts/stop.ps1`.

## Documentos de diseño

| Prefijo | Documento |
|---|---|
| DF | `docs/design/functional-design.md` (diseño funcional) |
| DT | `docs/design/technical-design.md` (diseño técnico Flutter) |
| DV | `docs/design/visual-design.md` (diseño visual y pantallas) |

La fase del plan no se apunta aquí: vive en los milestones de GitHub (DT 14.2).
