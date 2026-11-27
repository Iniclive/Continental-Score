---
description: Índice de la estrategia de pruebas (DT 14.1) y de cómo escribir tests en este proyecto. Léelo antes de escribir o cambiar cualquier test.
---

# Pruebas: índice operativo

## Niveles y herramientas (DT 14.1)

- **Niveles:** unitarias de dominio (`flutter_test`, `mocktail`), datos (`fake_cloud_firestore`), reglas de Firestore (emulador), widgets (`flutter_test` + overrides), integración (`integration_test` + emulador) y manuales en móviles reales.
  → [DT 14.1](../../docs/design/technical-design.md#141-estrategia-de-pruebas) · título: "14.1 Estrategia de pruebas"
- **Prioridad:** cálculo de puntuación y reglas de seguridad, porque un error ahí rompe la partida de todos.
  → [DT 14.1](../../docs/design/technical-design.md#141-estrategia-de-pruebas) · título: "14.1 Estrategia de pruebas"
- **`StandingsCalculator`:** bono fijo e incremental, cierres, empates 1-2-2-4, ganadores con `position == 1` y eliminados al final sin posición.
  → [DT 9.2](../../docs/design/technical-design.md#92-cálculo-de-totales-puro-y-probado) · título: "9.2 Cálculo de totales (puro y probado)"
- **Reglas de Firestore en el emulador:** solo el anfitrión inicia, repite, cambia `expectedPlayers`, elimina y apunta por otros; cualquier jugador avanza solo si existen las puntuaciones de `activeSlots`; solo se corrigen la ronda en curso y la anterior; `edits` inmutable. Incluye el **envío simultáneo de los dos últimos jugadores** (sin doble avance).
  → [DT 8.4](../../docs/design/technical-design.md#84-avance-de-ronda-y-reglas-de-seguridad-afectadas) · título: "8.4 Avance de ronda y reglas de seguridad afectadas"

## Cómo se escriben

- **`test/` espeja `lib/`:** `lib/features/game/domain/x.dart` → `test/features/game/domain/x_test.dart`.
  → [DT 4](../../docs/design/technical-design.md#4-estructura-de-carpetas) · título: "4. Estructura de carpetas"
- **Sustituir repositorios** con `ProviderScope(overrides: [...])`, sin tocar el código de producción.
  → [DT 3.2](../../docs/design/technical-design.md#32-dónde-viven-los-providers) · título: "3.2 Dónde viven los providers"
- **Dobles:** `mocktail` sin generación de código; `FakeCardDetector` para el escáner sin cámara.
  → [DT 10.1](../../docs/design/technical-design.md#101-diseño) · título: "10.1 Diseño"
- **Widgets:** los dumb, con sus parámetros; las pantallas, con estados loading, error, data y vacío; listas con texto grande y a 360 dp.
  → [DT 11.2](../../docs/design/technical-design.md#112-responsive-y-accesibilidad) · título: "11.2 Responsive y accesibilidad" · [DV 4.3](../../docs/design/visual-design.md#43-reglas-de-diseño-responsivo-y-accesibilidad) · título: "4.3 Reglas de diseño responsivo y accesibilidad"
- **Repositorios:** mapeadores DTO ↔ entidad y traducción de `FirebaseException` → `Failure`.
  → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) · título: "8.3 Reglas de la capa de datos"
- **Detector:** las fotos de referencia de `ml/fixtures/` sirven de prueba de integración.
  → [DT 19.6](../../docs/design/technical-design.md#196-validación-fuera-de-flutter) · título: "19.6 Validación fuera de Flutter"
- **Idioma:** nombres de tests (`test('...')`, `group('...')`) en inglés; comentarios en español (`CLAUDE.md`, "Idioma").

## Verificación y CI

- **Comandos:** `build_runner build` → `dart format --set-exit-if-changed` → `flutter analyze` → `flutter test`, igual en local (`/verify`) y en la CI. El trabajo de CI con emulador queda "más adelante".
  → [DT 14.2](../../docs/design/technical-design.md#142-repositorio-en-github-y-ci) · título: "14.2 Repositorio en GitHub y CI"

## Pendiente: no decidir sin preguntar

- **Herramienta para las pruebas de reglas:** DT 14.1 dice "emulador de Firebase", pero no con qué se escriben (por ejemplo, `@firebase/rules-unit-testing` en Node, que añadiría un `package.json`). Mientras tanto, el `firestore.rules` provisional (deniega todo) va sin test, por excepción aceptada. Se decide en el primer `firestore-change` con reglas reales, que añade sus tests.
- **Trabajo de CI con emulador:** previsto en DT 14.2 ("Más adelante"), sin fecha.
- **Cobertura mínima:** no definida.
