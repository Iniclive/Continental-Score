---
description: Índice de arquitectura, estado, navegación, dominio, errores y dependencias (DT 3-5, 7, 9, 12, 13). Léelo para dominio, casos de uso, providers, navegación o errores.
---

# Arquitectura y dominio: índice operativo

## Capas (DT 3)

- **Tres capas por feature:** `presentation` (UI y providers de estado) → `domain` (Dart puro) ← `data` (Firestore, TFLite, local).
  → [DT 3.1](../../docs/design/technical-design.md#31-capas-por-feature) · título: "3.1 Capas por feature"
- **Las 4 reglas de dependencia:** (1) `domain` no importa otras capas ni paquetes de plataforma, salvo `freezed_annotation`, `dart:` puro, `core/constants/` y `core/error/failure.dart`; (2) `presentation` nunca importa `data`; (3) los DTO no salen de `data`; (4) una feature no importa la `presentation` de otra.
  → [DT 3.1](../../docs/design/technical-design.md#31-capas-por-feature) · título: "3.1 Capas por feature"
- **Dónde viven los providers:** cableado (`FirebaseFirestore`, repositorios) en `data/providers/`, devolviendo el tipo de la interfaz; casos de uso, streams y controladores en `presentation/providers/`. `domain` no conoce Riverpod.
  → [DT 3.2](../../docs/design/technical-design.md#32-dónde-viven-los-providers) · título: "3.2 Dónde viven los providers"
- **Flujo de datos:** Firestore → DataSource → DTO → Mapper → Entidad → Repository → UseCase → Provider → `AsyncValue` → Widget. Los cálculos de negocio viven en el dominio.
  → [DT 3.3](../../docs/design/technical-design.md#33-flujo-de-datos-típico) · título: "3.3 Flujo de datos típico"

## Carpetas y features (DT 4)

- **Árbol del proyecto:** `lib/{core,shared,features,l10n}`, `bootstrap.dart`, `app.dart`; `test/` espeja `lib/`.
  → [DT 4](../../docs/design/technical-design.md#4-estructura-de-carpetas) · título: "4. Estructura de carpetas"
- **Estructura interna:** `domain/{entities,repositories,services,usecases}` (`services` para lógica pura que no es entidad ni caso de uso, como `StandingsCalculator`), `data/{datasources,models,mappers,repositories,providers}`, `presentation/{screens,widgets,providers}`. Solo se crean las carpetas necesarias.
  → [DT 4.1](../../docs/design/technical-design.md#41-estructura-interna-de-una-feature) · título: "4.1 Estructura interna de una feature"
- **Responsabilidades:** tabla de las 11 features (`home`, `session`, `game`, `setup`, `join`, `lobby`, `scoreboard`, `scoring`, `card_detection`, `corrections`, `results`). `game` es el núcleo: entidades, repositorios y providers de lectura compartidos.
  → [DT 4.2](../../docs/design/technical-design.md#42-contenido-y-responsabilidad-de-cada-feature) · título: "4.2 Contenido y responsabilidad de cada feature"

## Estado (DT 5)

- **Tipos de provider:** `@riverpod` función (dependencias), `Stream<T>` (Firestore), derivado con `ref.watch`, Notifier (formularios y acciones), `StatefulWidget` (estado efímero). `autoDispose` por defecto; `keepAlive` solo en sesión y `FirebaseFirestore`. Acciones con `AsyncValue.guard`; efectos con `ref.listen`, nunca en `build`.
  → [DT 5.2](../../docs/design/technical-design.md#52-tipos-de-provider-y-cuándo-usarlos) · título: "5.2 Tipos de provider y cuándo usarlos"
- **Ejemplos de referencia:** stream + derivado (`standings`), controlador (`ScoringController`) y navegación con `ref.listen`.
  → [DT 5.3](../../docs/design/technical-design.md#53-ejemplos) · título: "5.3 Ejemplos"

## Navegación (DT 7)

- **Rutas:** 12 rutas de `/` a `/game/:gameId/results`.
  → [DT 7.1](../../docs/design/technical-design.md#71-rutas) · título: "7.1 Rutas"
- **Reglas:** rutas como constantes de la clase `Routes` en `core/router/routes.dart`, nunca cadenas sueltas; `redirect` global por sesión (reconexión); navegación reactiva por `status` con `ref.listen`; deep links fuera de la v1.
  → [DT 7.2](../../docs/design/technical-design.md#72-reglas) · título: "7.2 Reglas"

## Dominio (DT 9)

- **Entidades:** `freezed` inmutables; enums `CardValue` (14), `RoundOutcome`, `BonusMode`, `GameStatus`, `PlayerStatus`, `SubmitResult`. La conversión a claves de Firestore solo se hace en los DTO. `Player` no lleva `order` (el hueco es el orden de unión) y `Game.totalRounds` se deriva de `rules.rounds`; el documento de Firestore sí los conserva.
  → [DT 9.1](../../docs/design/technical-design.md#91-entidades-principales-todas-freezed-inmutables) · título: "9.1 Entidades principales (todas `freezed`, inmutables)"
- **`StandingsCalculator`:** bono solo con `closedClean` (fijo `-step`, incremental `-step × ronda`); empates 1-2-2-4 solo en `assignPositions`; ganadores = `position == 1`; los eliminados van al final, sin posición, y no ganan.
  → [DT 9.2](../../docs/design/technical-design.md#92-cálculo-de-totales-puro-y-probado) · título: "9.2 Cálculo de totales (puro y probado)"
- **Casos de uso:** una clase por caso de uso, con un único `call` e interfaces por constructor.
  → [DT 9.3](../../docs/design/technical-design.md#93-casos-de-uso) · título: "9.3 Casos de uso"
- **Errores:** `sealed class Failure` en `core/error` (`GameNotFound`, `GameFull`, `GameAlreadyStarted`, `NameTaken`, `PermissionDeniedFailure`, `NetworkFailure`, `UnknownFailure`); `switch` exhaustivo en la UI.
  → [DT 9.4](../../docs/design/technical-design.md#94-errores-coreerror) · título: "9.4 Errores (`core/error`)"
- **Reglas de juego:** valores de cartas, bono, resultado de ronda y contratos.
  → [DF 4](../../docs/design/functional-design.md#4-reglas-de-juego-configurables) · título: "4. Reglas de juego configurables"

## Dependencias (DT 12)

- **De ejecución, por fase:** fase 1 (`material_ui`, Riverpod, `go_router`, `freezed_annotation`, `json_annotation`, `firebase_core`, `cloud_firestore`, `firebase_auth`, `shared_preferences`, l10n, `mobile_scanner`, `qr_flutter`, `share_plus`, `wakelock_plus`); fase 2 (`camera`, `tflite_flutter`, `image`, `permission_handler`); fase 7 (`firebase_app_check`).
  → [DT 12.1](../../docs/design/technical-design.md#121-de-ejecución-dependencies) · título: "12.1 De ejecución (`dependencies`)"
- **De desarrollo:** `build_runner`, `freezed`, `json_serializable`, `riverpod_generator`, `riverpod_lint` (solo en `plugins:` de `analysis_options.yaml`, no en `pubspec.yaml`), `flutter_lints`, `mocktail` y `fake_cloud_firestore`.
  → [DT 12.2](../../docs/design/technical-design.md#122-de-desarrollo-dev_dependencies) · título: "12.2 De desarrollo (`dev_dependencies`)"
- **No se añaden:** `get_it`, `injectable`, `provider`, `bloc`, `dartz`, `fpdart`, Cloud Functions, Cloud Storage y `firebase_dynamic_links`.
  → [DT 12.3](../../docs/design/technical-design.md#123-decisiones-sobre-lo-que-no-se-añade) · título: "12.3 Decisiones sobre lo que NO se añade"

## Lista de comprobación (DT 13)

- Organización por feature, imports `package:`, un archivo por clase pública → [DT 13.1](../../docs/design/technical-design.md#131-estructura-y-organización) · título: "13.1 Estructura y organización"
- Widgets en clases, `const`, `build` pequeños, `dispose`, `ListView.builder`, `Key` → [DT 13.2](../../docs/design/technical-design.md#132-widgets) · título: "13.2 Widgets"
- Un solo gestor de estado, inmutable, `watch`/`read`/`listen`, `select` → [DT 13.3](../../docs/design/technical-design.md#133-estado) · título: "13.3 Estado"
- Dominio puro, DTO separados, `Failure`, DI por constructor, sin `dynamic` ni `!` → [DT 13.4](../../docs/design/technical-design.md#134-datos-y-dominio) · título: "13.4 Datos y dominio"
- Un listener compartido, inferencia fuera de la UI, `RepaintBoundary` → [DT 13.6](../../docs/design/technical-design.md#136-rendimiento) · título: "13.6 Rendimiento"
- Lint estricto, código generado fuera de Git, secretos fuera del repo → [DT 13.7](../../docs/design/technical-design.md#137-calidad-y-proceso) · título: "13.7 Calidad y proceso"

## Pendiente: no decidir sin preguntar

- **Hooks de Flutter:** DT 5.2 los menciona, pero `flutter_hooks` no está en DT 12. Usa `StatefulWidget` mientras no se decida.
- **Versiones mínimas:** fijadas para la fase 1 en el README (Android 24, iOS 15.0); hay que revisarlas al añadir los paquetes de la fase 2 → [DT 16.2](../../docs/design/technical-design.md#162-pendientes-que-se-resolverán-durante-el-desarrollo), punto 1.
- **Identificadores** `com.iniclive.continental_score` (Android) y `com.iniclive.continentalScore` (iOS): son provisionales y cambiarlos obliga a repetir `flutterfire configure` → DT 16.2, punto 3.
