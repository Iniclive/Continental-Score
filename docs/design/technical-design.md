---
title: "App de marcador para Continental"
subtitle: "Documento de diseño técnico Flutter (v1.2)"
date: "27 de noviembre de 2026"
lang: es
---

# 1. Objetivo y alcance del documento

Este documento traduce el **diseño funcional v0.2** (`functional-design.md`, "DF") a un **diseño técnico a nivel de Flutter**: arquitectura, estructura de carpetas, organización de widgets, dependencias y buenas prácticas que se aplicarán durante el desarrollo.

**Qué recoge**

- Arquitectura por capas y reglas de dependencia (sección 3).
- Estructura de carpetas propuesta (sección 4).
- Organización de widgets por pantalla: presentacionales ("dumb") y de feature ("smart") (sección 6).
- Gestión de estado, navegación, datos, visión y tema (secciones 5 y 7 a 11).
- Dependencias necesarias, agrupadas por fase (sección 12).
- Buenas prácticas, con su forma de aplicarlas y de verificarlas (sección 13).
- Estrategia de pruebas y calidad (sección 14), y plan por fases alineado con el diseño funcional (sección 15).
- Licencia del proyecto y publicación en tiendas (sección 18).
- Pipeline de entrenamiento del detector y exportación a TFLite (sección 19).

**Qué no recoge:** estilos visuales, maquetas y textos de interfaz, que están en el **diseño visual y de pantallas v1.1** (`visual-design.md`, "DV").

**Convenciones**

- **Decisión:** punto acordado o adoptado en este documento.
- **Propuesta / abierto:** pendiente de confirmar (sección 16).
- Las referencias del tipo "(DF 5.5)" apuntan a la sección 5.5 del diseño funcional, y "(DV 5.6)" a la del diseño visual.

> **Aviso sobre versiones:** este documento no fija versiones de paquetes. Antes de crear el proyecto hay que comprobar en pub.dev la última versión estable y la compatibilidad entre `freezed`, `json_serializable`, `riverpod_generator` y la versión de Dart/Flutter instalada.

> **Versión 1.1:** cierra los puntos abiertos de la v0.1 (sección 16), introduce algunos cambios sobre el diseño funcional (sección 17), y añade la decisión de licencia y publicación en tiendas (sección 18) y el pipeline de entrenamiento con exportación a TFLite (sección 19).
>
> **Versión 1.2:** sincronizada con DF v0.2 y DV v1.1. Los cambios de la sección 17 ya están incorporados al DF.

# 2. Resumen de decisiones técnicas

| Tema | Decisión | Motivo principal |
|---|---|---|
| Framework | Flutter (no FlutterFlow), Android e iOS | Requisito del proyecto (DF 3) |
| Arquitectura | **Clean Architecture por feature**: `presentation`, `domain`, `data` | Separa UI, reglas de negocio y Firebase; facilita pruebas y cambiar el modelo de visión |
| Gestor de estado | **Riverpod** con generación de código (`riverpod_generator`) | Ver sección 5 |
| Modelos | **Inmutables** con `freezed` + `json_serializable` | Sin código repetitivo, igualdad por valor y `copyWith` |
| Inyección de dependencias | Los propios providers de Riverpod | Sin `get_it` ni otro contenedor adicional |
| Navegación | `go_router`, rutas declarativas y `redirect` por estado de sesión | Deep links futuros y guards (DF 5.10, 12.7) |
| Backend | Cloud Firestore + autenticación anónima, sin Cloud Functions | Restricción del diseño funcional (DF 7) |
| Visión | Detector TFLite en el móvil, **detrás de una interfaz** del dominio | Modelo intercambiable (DF 10) |
| Errores | Jerarquía `sealed` de `Failure` lanzada por repositorios; la UI usa `AsyncValue` | Errores tipados y estados loading/error/data explícitos |
| Tema | Material 3 centralizado en `ThemeData` + tokens de diseño | Estilos genéricos de Google (DF 2.2) |
| Textos | Localización con ARB (`flutter_localizations` + `intl`), **solo español** | Sin textos literales en widgets |
| Código generado | **No se versiona** (`*.g.dart`, `*.freezed.dart`); CI ejecuta `build_runner` | Diffs limpios |
| Avance de ronda | Lo ejecuta el **último jugador que envía su puntuación**, en una transacción de Firestore (sección 8.4) | Sin Cloud Functions y sin depender de que el móvil del anfitrión siga abierto |
| Empates | Posición compartida y se salta la siguiente (1, 2, 2, 4) | Criterio cerrado (sección 9.2) |
| Repositorio | **GitHub**, público, con CI en GitHub Actions: https://github.com/Iniclive/Continental-Score | Control de versiones y comprobaciones automáticas (sección 14.2) |
| Licencia | **AGPL-3.0** para todo el proyecto | Es la condición de uso gratuito de Ultralytics YOLO en proyectos abiertos (sección 18) |
| Entrenamiento del detector | **Ultralytics YOLO**, con exportación a LiteRT/TFLite | Flujo ya conocido, adaptado a 14 clases (sección 19) |

# 3. Arquitectura

## 3.1 Capas por feature

Cada feature se divide en tres capas:

- **presentation**: pantallas, widgets, y los providers de Riverpod que exponen estado a la UI (controladores y streams). Depende de `domain`.
- **domain**: Dart puro. Entidades, interfaces de repositorio y casos de uso. **No importa Flutter, Firebase ni Riverpod.**
- **data**: implementación de los repositorios, fuentes de datos (Firestore, TFLite, almacenamiento local), DTOs y mapeadores. Depende de `domain`.

```
presentation ──▶ domain ◀── data
   (UI + estado)   (reglas)   (Firestore, TFLite, local)
```

**Reglas de dependencia (se comprueban en revisión de código):**

1. `domain` no depende de ninguna otra capa ni de paquetes de plataforma (solo `freezed_annotation` para las entidades).
2. `presentation` nunca importa `data`: usa casos de uso y repositorios por su interfaz. Solo el **cableado** (providers de repositorio) conoce las implementaciones.
3. Los DTO de Firestore (con `Timestamp`, `DocumentSnapshot`...) no salen de `data`: se convierten a entidades con mapeadores.
4. Una feature no importa la `presentation` de otra. Lo compartido sube a `game` (dominio y datos comunes), a `shared/widgets` o a `core`.

## 3.2 Dónde viven los providers

- **Cableado de datos** (`FirebaseFirestore`, repositorios, fuentes de datos): en `data/providers/`, devolviendo el **tipo de la interfaz** del dominio.
- **Casos de uso, streams y controladores**: en `presentation/providers/`.
- `domain` se mantiene sin dependencias de Riverpod.

Las pruebas sustituyen cualquier repositorio con `overrides` de `ProviderScope`, sin tocar el código de producción.

## 3.3 Flujo de datos típico

```
Firestore ──stream──▶ DataSource ──DTO──▶ Mapper ──▶ Entidad ──▶ Repository (interfaz)
                                                                      │
Widget ◀── AsyncValue ◀── StreamProvider / Notifier ◀── UseCase ◀─────┘
```

Los **cálculos de negocio** (totales, bonos, clasificación, ronda completa) viven en el dominio como clases puras, no en widgets ni en el acceso a datos (DF 7, "Cálculo de totales").

# 4. Estructura de carpetas

```
continental_score/
├─ LICENSE                          # AGPL-3.0 (sección 18)
├─ .gitignore
├─ .github/workflows/ci.yml        # integración continua (sección 14.2)
├─ pubspec.yaml
├─ analysis_options.yaml
├─ l10n.yaml
├─ firebase.json
├─ firestore.rules                  # reglas de seguridad (DF 8), versionadas
├─ firestore.indexes.json
├─ assets/
│  ├─ models/
│  │  ├─ card_detector.tflite
│  │  ├─ labels.txt
│  │  └─ MODEL_INFO.md                # versión de Ultralytics, imgsz, cuantización, métricas (19.7)
│  └─ images/
├─ android/  ios/                   # generados por Flutter
├─ test/                            # espeja la estructura de lib/
├─ integration_test/
├─ ml/                              # entrenamiento del detector (sección 19)
└─ lib/
   ├─ main.dart                     # punto de entrada mínimo
   ├─ bootstrap.dart                # Firebase.initializeApp, App Check, ProviderScope
   ├─ app.dart                      # MaterialApp.router (tema, router, l10n)
   ├─ firebase_options.dart         # generado por flutterfire configure
   ├─ l10n/
   │  └─ app_es.arb
   ├─ core/
   │  ├─ constants/                 # longitud del código, alfabeto sin 0/O/1/I, límites
   │  ├─ error/                     # Failure (sealed) y mapeo de excepciones
   │  ├─ firebase/                  # providers de FirebaseFirestore/FirebaseAuth, convertidores
   │  ├─ router/                    # app_router.dart, routes.dart, redirects
   │  ├─ theme/                     # app_theme.dart, app_spacing.dart, app_radius.dart
   │  └─ utils/                     # extensiones, helpers puros
   ├─ shared/
   │  └─ widgets/                   # widgets genéricos sin conocimiento del dominio
   └─ features/
      ├─ home/                      # pantalla de inicio (solo presentation)
      ├─ session/                   # auth anónima, sesión local, reconexión
      ├─ game/                      # NÚCLEO compartido: entidades, repos y datos de la partida
      ├─ setup/                     # crear partida (2 pantallas)
      ├─ join/                      # unirse (QR / código, invitación, nombre)
      ├─ lobby/                     # sala de espera
      ├─ scoreboard/                # pantalla de juego
      ├─ scoring/                   # puntuar: escáner, manual y confirmación
      ├─ card_detection/            # visión: interfaz de dominio + implementación TFLite
      ├─ corrections/               # corrección de la última ronda (propia o, el anfitrión, de cualquiera)
      └─ results/                   # resumen final y repetir partida
```

## 4.1 Estructura interna de una feature

```
features/<feature>/
├─ domain/
│  ├─ entities/        # modelos freezed (puros)
│  ├─ repositories/    # interfaces abstractas
│  ├─ services/        # lógica pura que no es entidad ni caso de uso (StandingsCalculator)
│  └─ usecases/        # una clase por caso de uso
├─ data/
│  ├─ datasources/     # Firestore, TFLite, shared_preferences
│  ├─ models/          # DTOs freezed + json_serializable
│  ├─ mappers/         # DTO <-> entidad
│  ├─ repositories/    # implementaciones
│  └─ providers/       # cableado Riverpod de data
└─ presentation/
   ├─ screens/         # widgets de pantalla (smart)
   ├─ widgets/         # widgets propios de la feature (mayoría dumb)
   └─ providers/       # casos de uso, streams, controladores
```

Una feature **solo crea las carpetas que necesita**. Por ejemplo, `lobby` no tiene `data` propia porque reutiliza los repositorios de `game`.

## 4.2 Contenido y responsabilidad de cada feature

| Feature | Responsabilidad | Domain destacado | Data destacado |
|---|---|---|---|
| `home` | Pantalla de inicio con las dos acciones de entrada (DF 5.1) | (solo `presentation`) | (no tiene) |
| `session` | Identidad anónima y reconexión (DF 5.10) | `Session`, `RestoreSessionUseCase` | `AuthDataSource`, `SessionLocalDataSource` (`shared_preferences`) |
| `game` | Modelo y acceso a la partida, jugadores y puntuaciones | `Game`, `GameRules`, `Player`, `Score`, `ScoreEdit`, `CardValue`, `RoundOutcome`, `Standing`, `StandingsCalculator`, `InviteCodeGenerator`, repositorios y sus datos de entrada (`NewGame`, `ScoreDraft`, `ScoreCorrection`) | `GameFirestoreDataSource`, DTOs, mapeadores |
| `setup` | Crear partida en 2 pantallas (DF 5.2) | `CreateGameUseCase`, `GameRules.defaults()`, `DefaultRounds` (7 contratos) | (usa `game`) |
| `join` | Unirse por QR/código (DF 5.3) | `JoinGameUseCase`, `ResolveInviteUseCase` | (usa `game`) |
| `lobby` | Sala de espera y arranque (DF 5.4) | `StartGameUseCase`, `UpdateExpectedPlayersUseCase` (solo anfitrión, entre unidos y 8) | (usa `game`) |
| `scoreboard` | Pantalla de juego y progreso de ronda (DF 5.5, 5.8) | `GetRoundProgressUseCase` (quién ha apuntado y quién falta) | (usa `game`) |
| `scoring` | Puntuar y confirmar (DF 5.6) | `SubmitScoreUseCase` (guarda y, si era el último, avanza la ronda), `CalculateHandPointsUseCase` | (usa `game`) |
| `card_detection` | Detección de cartas (DF 6) | `CardDetector` (interfaz), `DetectedCard`, `CardFrame`, `StabilityTracker` | `TfliteCardDetector`, `CardLabelMapper`, preprocesado de imagen |
| `corrections` | Corregir la última ronda (DF 5.7) y acciones del anfitrión sobre ausentes (DF 5.11) | `CorrectScoreUseCase`, `RemovePlayerUseCase`, `SubmitOnBehalfUseCase` | (usa `game`) |
| `results` | Ganador y repetir partida (DF 5.9) | `RepeatGameUseCase`, `ComputeWinnersUseCase` | (usa `game`) |

> **`game` como núcleo compartido:** casi todas las features leen y escriben las mismas colecciones de Firestore. Para no duplicar fuentes de datos, `game` concentra entidades, interfaces de repositorio, implementaciones y los providers de lectura (partida, jugadores, puntuaciones, clasificación). Las demás features aportan casos de uso y UI propios.

# 5. Gestión de estado

## 5.1 Decisión: Riverpod

Se adopta **Riverpod** (con `riverpod_generator`) por estas razones:

1. **Streams de Firestore de primera clase:** la app es, sobre todo, un conjunto de streams en tiempo real (partida, jugadores, puntuaciones). `StreamProvider` y `AsyncValue` modelan de forma directa `loading / error / data`.
2. **Inyección de dependencias integrada:** los providers hacen de contenedor DI, con `overrides` en pruebas. No hace falta `get_it`.
3. **Derivación y recomputación eficiente:** la clasificación se deriva de partida + jugadores + puntuaciones con un provider que se recalcula solo cuando cambia alguna entrada, y `select` evita reconstruir widgets por campos que no usan.
4. **Seguro en compilación y sin `BuildContext`:** la lógica de estado se puede probar sin widgets.
5. **Encaja con `freezed`:** estado inmutable y generación de código comparten flujo (`build_runner`).

**Alternativa considerada:** Bloc/Cubit, más formal y cercano a Angular/RxJS, pero con más código por pantalla. Es una opción válida; se descarta aquí por la cantidad de streams y el tamaño reducido de la app.

## 5.2 Tipos de provider y cuándo usarlos

| Necesidad | Herramienta | Ejemplo |
|---|---|---|
| Dependencia (cliente, repositorio, caso de uso) | `@riverpod` función | `gameRepositoryProvider`, `submitScoreUseCaseProvider` |
| Stream de Firestore | `@riverpod Stream<T>` | `gameProvider(gameId)`, `playersProvider(gameId)`, `scoresProvider(gameId)` |
| Dato derivado | `@riverpod` función que hace `ref.watch` de otros | `standingsProvider(gameId)`, `roundProgressProvider(gameId)` |
| Estado de formulario o acción | `@riverpod class ... extends _$...` (Notifier) | `SetupFormController`, `ScoringController`, `JoinController` |
| Estado efímero de un solo widget | `StatefulWidget` / hooks de Flutter | `TextEditingController`, animación |

Reglas:

- **`autoDispose` por defecto** (es el comportamiento de `riverpod_generator`). Solo se usa `keepAlive: true` en lo realmente global (sesión, `FirebaseFirestore`).
- Las **acciones** (enviar puntuación, unirse) viven en Notifiers con `AsyncValue.guard`, de modo que la UI reacciona a `loading` y `error`.
- Los **efectos secundarios** (navegar, mostrar un SnackBar, vibrar) se hacen con `ref.listen`, **nunca dentro de `build`**.

## 5.3 Ejemplos

**Stream y derivado:**

```dart
@riverpod
Stream<List<Score>> scores(Ref ref, String gameId) =>
    ref.watch(scoreRepositoryProvider).watchScores(gameId);

@riverpod
List<Standing> standings(Ref ref, String gameId) {
  final game = ref.watch(gameProvider(gameId)).requireValue;
  final players = ref.watch(playersProvider(gameId)).requireValue;
  final scores = ref.watch(scoresProvider(gameId)).requireValue;
  return const StandingsCalculator().calculate(
    rules: game.rules,
    players: players,
    scores: scores,
  );
}
```

> En la práctica, `requireValue` solo se usa si una pantalla superior ya garantiza que los datos están cargados. Si no, se propaga el `AsyncValue` o se combinan con un `AsyncValue` agregado.

**Controlador de acción:**

```dart
@riverpod
class ScoringController extends _$ScoringController {
  @override
  FutureOr<void> build() {}

  Future<void> submit(String gameId, ScoreDraft draft) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(submitScoreUseCaseProvider).call(gameId, draft),
    );
  }
}
```

**Efecto secundario con `ref.listen` (navegar al cambiar el estado de la partida):**

```dart
ref.listen(gameProvider(gameId), (previous, next) {
  final status = next.value?.status;
  if (status == GameStatus.playing && previous?.value?.status == GameStatus.lobby) {
    context.go(Routes.game(gameId));
  }
});
```

# 6. Organización de widgets

## 6.1 Principios

1. **Widget = componente.** Se compone con widgets pequeños y reutilizables.
2. **Tres tipos de widget**, según su responsabilidad:

| Tipo | Qué hace | Conoce Riverpod | Dónde vive |
|---|---|---|---|
| **Presentacional (dumb)** | Recibe datos y callbacks por constructor y pinta | No | `shared/widgets` (genéricos) o `<feature>/presentation/widgets` |
| **De feature (smart)** | Observa providers, ejecuta acciones y pasa datos a los dumb | Sí (`ConsumerWidget`) | `<feature>/presentation/widgets` o `screens` |
| **Pantalla (screen)** | Widget raíz de una ruta. Compone smart y dumb, gestiona efectos con `ref.listen` | Sí | `<feature>/presentation/screens` |

3. **Extraer en clases, no en métodos** (`HeaderWidget`, no `Widget _buildHeader()`), para poder marcar `const` y que Flutter optimice los rebuilds.
4. **Los dumb son la mayoría.** Se prueban solo con sus parámetros y no dependen de ninguna otra capa.
5. **Un widget, una responsabilidad.** Un `build` de más de ~50-80 líneas o con más de 3-4 niveles de anidamiento se divide.
6. **Los widgets reutilizados por varias features** (por ejemplo, la lista de clasificación en la pantalla de juego y en el resumen final) suben a `game/presentation/widgets` o a `shared/widgets`.

## 6.2 Ejemplo de widget dumb

```dart
class StandingTile extends StatelessWidget {
  const StandingTile({
    super.key,
    required this.standing,
    this.isMe = false,
    this.hasSubmitted = false,
    this.onOpenHistory,
  });

  final Standing standing;
  final bool isMe;
  final bool hasSubmitted;
  final ValueChanged<ScoreRoundBreakdown>? onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpansionTile(
      leading: Text('${standing.position}', style: theme.textTheme.titleMedium),
      title: Text(standing.playerName),
      trailing: Text('${standing.total}'),
      children: [
        RoundBreakdown(rounds: standing.rounds, onOpenHistory: onOpenHistory),
      ],
    );
  }
}
```

## 6.3 Mapa de widgets por pantalla

### Inicio (DF 5.1)

| Widget | Tipo |
|---|---|
| `HomeScreen` | Pantalla |
| `PrimaryButton` ("Crear partida") y `SecondaryButton` ("Unirse a partida") | Dumb (`shared`, sección 6.4) |

### Crear partida (DF 5.2)

| Widget | Tipo | Notas |
|---|---|---|
| `SetupFlowScreen` | Pantalla (smart) | Contiene el flujo de 2 pantallas |
| `SetupStepper` / `StepIndicator` | Dumb | Indicador de paso |
| `CardValuesStep` | Smart | Lee y edita `SetupFormController` |
| `CardValueField` | Dumb | Un campo por clase de carta (14) |
| `CardValueGroup` | Dumb | Grupo plegable ("Otras cartas") |
| `RestoreDefaultsButton` | Dumb | Callback al controlador |
| `GameSettingsStep` | Smart | Segunda pantalla: nombre del anfitrión, jugadores, rondas y bono |
| `PlayerCountSelector` | Dumb | 2 a 8 jugadores |
| `RoundCountSelector` | Dumb | Número de rondas (7 por defecto) con la lista de contratos resultante: siempre las primeras N de `DefaultRounds` |
| `GoOutBonusSelector` | Dumb | Sin bono / fijo (-10) / incremental (-10 × ronda) |
| `InviteCard` (QR + código + compartir) | Dumb | Reutilizable en lobby |

Estado: `SetupFormController` (Notifier con un estado `freezed` `SetupFormState`: valores de cartas, número de jugadores, número de rondas, modo de bono y nombre).

### Unirse (DF 5.3)

| Widget | Tipo |
|---|---|
| `JoinScreen` (escáner QR o campo de código) | Pantalla (smart) |
| `QrScannerView` | Dumb (envuelve `mobile_scanner`, emite `onDetect`) |
| `InviteCodeField` | Dumb (validación del formato de 6 caracteres) |
| `InvitationScreen` ("[Anfitrión] te ha invitado...") | Pantalla (smart) |
| `PlayerNameScreen` | Pantalla (smart) |
| `ReclaimSlotScreen` (lista de jugadores para recuperar la posición) | Pantalla (smart) |
| `JoinErrorView` (no encontrada o caducada, completa, sin conexión) | Dumb |

Estado: `JoinController`, que traduce los `Failure` (`GameNotFound`, `GameFull`, `GameAlreadyStarted`, `NameTaken`, `NetworkFailure`) en estados de UI. `GameAlreadyStarted` no se muestra como error: tras la invitación lleva a `ReclaimSlotScreen`, y de ahí a la pantalla de juego.

### Lobby (DF 5.4)

| Widget | Tipo |
|---|---|
| `LobbyScreen` | Pantalla (smart). Escucha el estado de la partida y navega a juego |
| `PlayerCounter` ("2/4") | Dumb |
| `PlayerSlotTile` (cargando / nombre con check) | Dumb |
| `InviteCard` | Dumb (compartido con `setup`) |
| `ExpectedPlayersStepper` (− / +) | Dumb, visible solo para el anfitrión |
| `AutoStartCountdown` | Smart. Cuenta atrás de 3 s en el móvil del anfitrión al completarse el cupo; "Empezar ahora" y "Cancelar" |

### Pantalla de juego (DF 5.5, 5.8)

| Widget | Tipo | Notas |
|---|---|---|
| `ScoreboardScreen` | Pantalla (smart) | Compone el resto |
| `RoundHeader` ("Ronda 2 → Trío y Escalera") | Dumb | |
| `StandingsPreview` | Smart (usa `select`) | Primeros puestos + el propio jugador |
| `StandingsList` | Dumb | Compartido con resultados (`game/presentation/widgets`) |
| `StandingTile` | Dumb | Fila expandible |
| `RoundBreakdown` | Dumb | "R1 12 · R2 -10 · R3 25" |
| `EditedScoreChip` (lápiz) | Dumb | Abre el historial |
| `ScoreEditsSheet` | Smart | Historial "Ronda 3: 25 → 18" |
| `PeerEditNotifier` | Smart (sin UI propia) | Escucha cambios de `edited` en puntuaciones ajenas y muestra un `SnackBar` discreto con `ref.listen` |
| `FullStandingsSheet` | Smart | `DraggableScrollableSheet` con la lista completa |
| `ScoreActions` | Smart | Alterna entre botón **Puntuar** y mensaje de espera según si ya apuntó |
| `CorrectionIconButton` | Dumb | Lleva a `corrections` |
| `HostPlayerActions` | Smart, solo anfitrión | En la fila desplegada de otro jugador: corregir, apuntar por él, eliminarlo (con `ConfirmDialog`) |

### Puntuar (DF 5.6)

| Widget | Tipo | Notas |
|---|---|---|
| `ScoringScreen` | Pantalla (smart) | Abre el escáner automáticamente con la opción manual siempre visible. Recibe opcionalmente el `slot` del jugador por el que apunta el anfitrión |
| `OutcomeSelector` | Dumb | No cerró / cerró / cerró sin cartas |
| `ScannerView` | Smart | Vista de cámara + overlay; usa `ScannerController` |
| `DetectionOverlay` | Dumb (`CustomPainter`) | Cajas y marco guía verde/neutro; con `RepaintBoundary` |
| `LiveHandCounter` ("7 cartas · 38 pts") | Dumb | |
| `ScanActions` (Capturar / Introducir a mano) | Dumb | |
| `ConfirmHandScreen` | Pantalla (smart) | **La misma** para escaneo y entrada manual (DF 10) |
| `CardCountEditor` | Dumb | Lista de cartas agrupadas por valor |
| `CardCountRow` | Dumb | Valor, cantidad, +/− |
| `DoubleCloseWarning` | Dumb | Aviso de dos cierres (DF 4.3) |

Estado: `ScoreDraftController` (mano en construcción, `Map<CardValue, int>`) y `ScannerController` (estado de la cámara y detecciones).

### Corrección (DF 5.7)

| Widget | Tipo |
|---|---|
| `CorrectionScreen` | Pantalla (smart): puntos de la ronda en curso (si ya se envió) o de la anterior; propios o, para el anfitrión, de cualquier jugador |
| `CorrectionForm` | Dumb (reutiliza `CardCountEditor` y `OutcomeSelector`) |

### Resumen final (DF 5.9)

| Widget | Tipo |
|---|---|
| `ResultsScreen` | Pantalla (smart) |
| `WinnerBanner` (incluye empates) | Dumb |
| `StandingsList` (completa, expandida) | Dumb (compartido) |
| `RepeatGameButton` | Smart (solo anfitrión) |
| `WaitingForHostView` + botón salir | Dumb |
| `RematchBanner` ("Unirse a la nueva partida") | Smart: aparece cuando `nextGameId != null` y une con un toque |
| `CorrectionIconButton` | Dumb (compartido): corregir la última ronda mientras no haya revancha |

## 6.4 Widgets compartidos (`shared/widgets`)

Genéricos y sin conocimiento del dominio: `AppScaffold`, `PrimaryButton`, `SecondaryButton`, `AsyncValueView<T>` (loading/error/data uniforme), `LoadingView`, `ErrorView`, `EmptyView`, `ConfirmDialog`, `SectionHeader`. `AsyncValueView` evita repetir el `when(loading:, error:, data:)` en cada pantalla.

# 7. Navegación (`go_router`)

## 7.1 Rutas

| Ruta | Pantalla |
|---|---|
| `/` | `HomeScreen` |
| `/create` | `SetupFlowScreen` |
| `/join` | `JoinScreen` (parámetro opcional `?code=`) |
| `/join/:gameId/invite` | `InvitationScreen` |
| `/join/:gameId/name` | `PlayerNameScreen` |
| `/join/:gameId/reclaim` | `ReclaimSlotScreen` (reconexión: elegir quién eres en una partida iniciada) |
| `/game/:gameId/lobby` | `LobbyScreen` |
| `/game/:gameId` | `ScoreboardScreen` |
| `/game/:gameId/score` | `ScoringScreen` |
| `/game/:gameId/score/confirm` | `ConfirmHandScreen` |
| `/game/:gameId/correct` | `CorrectionScreen` |
| `/game/:gameId/results` | `ResultsScreen` |

## 7.2 Reglas

- **Rutas como constantes en `routes.dart`** (clase `Routes`, con funciones para las que llevan parámetros, como `Routes.game(gameId)`); nunca cadenas sueltas en los widgets. Se descarta `TypedGoRoute` para no añadir `go_router_builder`.
- **`redirect` global** basado en la sesión: al arrancar, si `RestoreSessionUseCase` encuentra una partida activa del usuario, se entra directamente en su estado (lobby, juego o resultados), lo que cubre la reconexión automática (DF 5.10).
- **Navegación reactiva por estado:** al pasar `status` de `lobby` a `playing` y de `playing` a `finished`, las pantallas navegan con `ref.listen`.
- **Deep links** (DF 12.7): **decidido: se dejan para más adelante** (fuera de la v1), pero la ruta `/join?code=...` ya queda definida para activarlos después con App Links / Universal Links.

# 8. Capa de datos (Firestore)

## 8.1 Mapa de colecciones (DF 7)

```
games/{gameId}
games/{gameId}/players/{slot}
games/{gameId}/scores/{round}_{slot}
games/{gameId}/scores/{id}/edits/{editId}
```

## 8.2 Repositorios (interfaces en `game/domain/repositories`)

```dart
abstract interface class GameRepository {
  Stream<Game> watchGame(String gameId);
  Future<String> createGame(NewGame newGame);          // devuelve el código
  Future<void> startGame(String gameId);
  Future<String> repeatGame(String gameId);            // devuelve nextGameId
}

abstract interface class PlayerRepository {
  Stream<List<Player>> watchPlayers(String gameId);
  Future<Player> join(String gameId, String name);     // elige hueco libre
  Future<void> leave(String gameId, int slot);         // solo en lobby
  Future<void> remove(String gameId, int slot);        // anfitrión, partida iniciada: status = removed
  Future<void> setExpectedPlayers(String gameId, int expected); // anfitrión, lobby
  Future<void> reclaim(String gameId, int slot);       // reconexión: actualiza uid
}

abstract interface class ScoreRepository {
  Stream<List<Score>> watchScores(String gameId);
  Stream<List<ScoreEdit>> watchEdits(String gameId, String scoreId);
  /// Guarda la puntuación y, si es la última pendiente de la ronda, avanza la ronda
  /// o finaliza la partida en la misma transacción (sección 8.4).
  /// `draft.slot` puede ser de otro jugador si quien envía es el anfitrión.
  Future<SubmitResult> submit(String gameId, ScoreDraft draft);
  Future<void> correct(String gameId, ScoreCorrection correction);
}
```

## 8.3 Reglas de la capa de datos

1. **DTO ≠ entidad.** Los DTO (`freezed` + `json_serializable`) reflejan el documento de Firestore, con convertidores para `Timestamp` ↔ `DateTime`. Los mapeadores producen entidades puras.
2. **Los repositorios traducen errores:** `FirebaseException` → `Failure` tipado (`PermissionDeniedFailure`, `NetworkFailure`, `GameNotFound`...). Ninguna excepción de Firebase llega a `presentation`.
3. **Un listener por colección y partida**, compartido entre widgets mediante providers (`autoDispose`). No se abren listeners por jugador ni por widget. Los listeners son lo que más consume (DF 3.1).
4. **Unirse (hueco como ID):** el cliente lee los jugadores existentes, elige el primer hueco libre y lo crea con `set`; las reglas rechazan crear un hueco ya ocupado. Si hay conflicto de carrera, se reintenta con el siguiente hueco libre.
5. **Corrección atómica:** actualizar la puntuación (con `edited = true`) y crear el documento de `edits` (valores anteriores y nuevos de `cardPoints` y `outcome`, `editedByUid`, `editedAt`) en un mismo `WriteBatch`, para que el registro nunca quede desincronizado (DF 5.7).
6. **Marcas de tiempo:** `FieldValue.serverTimestamp()` en `submittedAt`, `editedAt` y `joinedAt`, para no depender del reloj del móvil.
7. **Avance de ronda:** lo ejecuta el último jugador que envía su puntuación, en la misma transacción que la guarda (sección 8.4). No hay provider ni proceso aparte que dependa del anfitrión.
8. **Código de invitación:** se genera en el dominio (`InviteCodeGenerator`) con el alfabeto sin 0/O/1/I. La colisión se resuelve reintentando con otro código si el documento ya existe.
9. **TTL:** `expiresAt` se calcula en el dominio: 24 h al crear, renovado a 24 h en cada avance de ronda y al finalizar. Los documentos de `players` y `scores` llevan también su `expiresAt` para que la política TTL los borre (DF 7, "Limpieza").
10. **Reglas de Firestore** (`firestore.rules`) versionadas en el repo y **probadas con el emulador** (sección 14).

## 8.4 Avance de ronda y reglas de seguridad afectadas

`ScoreRepository.submit` ejecuta una **transacción de Firestore**:

1. **Lee** el documento de la partida y los documentos de puntuación de los **demás** huecos de `activeSlots` en la ronda. Los IDs son deterministas (`{ronda}_{hueco}`), así que se pueden leer dentro de la transacción sin necesidad de consultas.
2. **Escribe** la propia puntuación (`{ronda}_{hueco}`).
3. Si todas las demás existen y `currentRound` sigue siendo la ronda enviada, **actualiza** la partida: `currentRound + 1` y renueva `expiresAt`. Si era la última ronda, además `status = finished` (con `currentRound = totalRounds + 1`, para que la última ronda sea la "anterior" a efectos de corrección).
4. Devuelve un `SubmitResult` (`submitted`, `roundAdvanced` o `gameFinished`) para que la UI reaccione.

```dart
enum SubmitResult { submitted, roundAdvanced, gameFinished }
```

**Propiedades que se buscan y se prueban:**

- **Atómico:** guardar la puntuación y avanzar la ronda no pueden quedar a medias.
- **Sin doble avance:** si dos jugadores envían casi a la vez, la transacción se reintenta y solo uno ve `currentRound == ronda` al final. Hay que cubrirlo con una prueba de envíos simultáneos contra el emulador.
- **Sin conexión:** las transacciones de Firestore no se completan sin red. El envío falla con `NetworkFailure` y la UI ofrece **reintentar**; no se guarda nada a medias.

**Cambios en las reglas de Firestore respecto al diseño funcional (DF 8):**

| Acción | Quién | Condición |
|---|---|---|
| Iniciar la partida (`lobby → playing`) y repetirla | Solo el anfitrión | `rules` inmutables una vez iniciada |
| Avanzar la ronda o finalizar | **Cualquier jugador de la partida** | Solo puede cambiar `currentRound` (+1) o `status` (`playing → finished`), y solo si existen las puntuaciones de todos los huecos de `activeSlots` en esa ronda (comprobado con `exists` / `existsAfter` sobre los IDs deterministas) |
| Enviar puntuación | Cada jugador la suya; **el anfitrión, la de cualquier jugador activo** | `round == currentRound`, sin repetir hueco; `submittedByUid` = quien envía |
| Corregir puntuación | Cada jugador la suya; **el anfitrión, cualquiera** | `round >= currentRound - 1`; sin cambiar `slot` ni `round`; crea `edits` en el mismo lote. Con la partida en `finished` se permite (última ronda) solo mientras `nextGameId == null` |
| Eliminar jugador (partida iniciada) | Solo el anfitrión | `status = removed` y quitar el hueco de `activeSlots`. Si con ello la ronda queda completa, la misma transacción avanza la ronda |
| Cambiar `expectedPlayers` | Solo el anfitrión | `status == lobby`, entre los unidos y 8 |

> **A validar en el emulador:** las reglas tienen un límite de accesos a documentos por petición (más alto en transacciones y lotes que en peticiones de un solo documento; cifras actuales en la documentación de Firebase). Con N jugadores, la comprobación necesita del orden de N accesos, lo que acota el número máximo de jugadores. Si el límite aprieta, la alternativa es mantener un contador `submittedCount` en el documento de la partida, incrementado dentro de la transacción y comprobado por las reglas.

# 9. Dominio: lógica de negocio

## 9.1 Entidades principales (todas `freezed`, inmutables)

```dart
enum CardValue { two, three, four, five, six, seven, eight, nine, ten, jack, queen, king, ace, joker }
enum RoundOutcome { none, closed, closedClean }
enum BonusMode { none, fixed, scaled }   // "scaled" = incremental en la UI
enum GameStatus { lobby, playing, finished }

@freezed
abstract class Score with _$Score {
  const factory Score({
    required int round,
    required int slot,
    required int cardPoints,
    required Map<CardValue, int> cards,
    required RoundOutcome outcome,
    DateTime? submittedAt,
    @Default(false) bool edited,
  }) = _Score;
}

@freezed
abstract class ScoreEdit with _$ScoreEdit {
  const factory ScoreEdit({
    required int previousCardPoints,
    required RoundOutcome previousOutcome,
    required int newCardPoints,
    required RoundOutcome newOutcome,
    required String editedByUid,
    DateTime? editedAt,
  }) = _ScoreEdit;
}
```

> Uso de **enums** con nombre en vez de cadenas ("K", "JOKER") dentro de la app. La conversión a las claves de Firestore se hace solo en los DTO.

> **`Player` sin `order`:** el hueco (`slot`) ya refleja el orden de unión y es el desempate visual de la clasificación (9.2), así que la entidad no lleva el campo `order` de DF 7. `Game.totalRounds` se deriva de `rules.rounds` en lugar de guardarse aparte. El cambio afecta solo a las entidades: el documento de Firestore (DF 7) conserva `order` y `totalRounds`, y es el DTO quien los escribe y los lee.

## 9.2 Cálculo de totales (puro y probado)

```dart
class StandingsCalculator {
  const StandingsCalculator();

  int bonusFor(Score score, GoOutBonus rule) {
    if (score.outcome != RoundOutcome.closedClean) return 0;
    return switch (rule.mode) {
      BonusMode.none => 0,
      BonusMode.fixed => -rule.step,
      BonusMode.scaled => -rule.step * score.round,
    };
  }

  // calculate(...): suma cardPoints + bonos por jugador, ordena de menor a mayor
  // (a igual total, por hueco de unión, solo para el orden visual) y llama a assignPositions.

  /// Posiciones con empates: los empatados comparten posición y se salta
  /// la siguiente (1, 2, 2, 4).
  List<Standing> assignPositions(List<Standing> sortedByTotal) {
    final result = <Standing>[];
    for (var i = 0; i < sortedByTotal.length; i++) {
      final current = sortedByTotal[i];
      final position = (i > 0 && current.total == result[i - 1].total)
          ? result[i - 1].position
          : i + 1;
      result.add(current.copyWith(position: position));
    }
    return result;
  }
}
```

**Empates (decidido):** `Standing` incluye el campo `position`. Los jugadores con el mismo total comparten posición y se salta la siguiente (1, 2, 2, 4). Los **ganadores** son todos los que tienen `position == 1`, y `WinnerBanner` los muestra a todos. Los jugadores **eliminados** ("Retirado") se colocan al final, sin posición (`position == null`) y no pueden ganar. El criterio vive solo en `assignPositions`, de modo que la pantalla de juego y el resumen final no lo reimplementan. Casos de uso relacionados: `ComputeWinnersUseCase`, `GetRoundProgressUseCase` (quién ha enviado y quién falta en la ronda actual, solo para la UI), `CalculateHandPointsUseCase` (mano + `cardValues` → puntos).

## 9.3 Casos de uso

Una clase por caso de uso, con un único método `call`. Reciben interfaces por constructor:

```dart
class SubmitScoreUseCase {
  SubmitScoreUseCase(this._scores);
  final ScoreRepository _scores;

  Future<void> call(String gameId, ScoreDraft draft) => _scores.submit(gameId, draft);
}
```

Un caso de uso que solo delega puede parecer innecesario, pero se mantiene por **coherencia** y porque suele crecer (validaciones, cálculo de puntos antes de guardar).

## 9.4 Errores (`core/error`)

```dart
sealed class Failure implements Exception {
  const Failure();
}
final class GameNotFound extends Failure { const GameNotFound(); }
final class GameFull extends Failure { const GameFull(); }
final class GameAlreadyStarted extends Failure { const GameAlreadyStarted(); }
final class NameTaken extends Failure { const NameTaken(); }
final class PermissionDeniedFailure extends Failure { const PermissionDeniedFailure(); }
final class NetworkFailure extends Failure { const NetworkFailure(); }
final class UnknownFailure extends Failure { const UnknownFailure(); }
```

Con `sealed`, los `switch` de la UI son exhaustivos: el compilador avisa si se añade un fallo sin tratarlo.

# 10. Visión por computador (`card_detection`)

## 10.1 Diseño

El dominio define una interfaz independiente de la plataforma y del modelo (DF 10: "modelo de detección intercambiable"):

```dart
abstract interface class CardDetector {
  Future<void> load();
  Future<List<DetectedCard>> detect(CardFrame frame);
  Future<void> dispose();
}

class CardFrame {            // sin tipos de `camera` en el dominio
  const CardFrame({required this.bytes, required this.width, required this.height,
                   required this.format, required this.rotation});
  // ...
}
```

Implementaciones:

- `TfliteCardDetector` (producción): carga `assets/models/card_detector.tflite`, ejecuta la inferencia en un **isolate** y mapea las etiquetas del modelo (los 14 valores de la sección 19.3) con `CardLabelMapper`. Con un modelo público de 52 clases, usado solo en el prototipo, la traducción `"10H"` → `CardValue.ten` también va ahí.
- `FakeCardDetector` (pruebas y desarrollo sin cámara): devuelve detecciones fijas.

## 10.2 Reglas

1. **La inferencia nunca corre en el isolate de UI.** Se procesa un fotograma cada vez: mientras hay uno en curso, **se descartan** los nuevos (*frame dropping*).
2. La conversión de imagen (YUV420 en Android, BGRA8888 en iOS) se aísla en `data`, para que el resto de la app no sepa nada del formato.
3. **`StabilityTracker`** (dominio, Dart puro): decide cuándo la detección es estable (más de ~1 s sin cambios) para pasar el marco a verde y capturar automáticamente. Al ser puro, se prueba sin cámara.
4. **El controlador de la cámara se libera** en `dispose` y al pasar la app a segundo plano (`WidgetsBindingObserver`).
5. **Riesgos de DF 6.3** (doble conteo, solapamiento, licencia) se tratan en el prototipo de la fase 2. Por eso el usuario siempre pasa por `ConfirmHandScreen` antes de guardar.
6. **Licencia del modelo:** decidido (sección 18): el proyecto es abierto bajo AGPL-3.0 y se entrena con Ultralytics YOLO. La interfaz aísla el riesgo residual de la App Store: cambiar de modelo no afecta a UI ni a dominio (plan B en 19.10).
7. Si el modelo no carga o no hay permiso de cámara, la app **degrada a entrada manual** sin bloquear la partida.
8. **Las formas de los tensores se leen del modelo al cargarlo** (orden de canales NCHW o NHWC, tamaño de entrada, formato de salida) y no se fijan en el código, porque dependen de la versión de Ultralytics con la que se exportó (19.2 y 19.7).

# 11. Tema, estilos y localización

## 11.1 Tema

- **Material 3** con `ColorScheme.fromSeed` y tema claro/oscuro, centralizado en `core/theme/app_theme.dart`.
- Los widgets leen estilos con `Theme.of(context)` (`colorScheme`, `textTheme`); **prohibidos los colores y tamaños de fuente sueltos** en los widgets.
- **Tokens de diseño** como constantes: `AppSpacing` (`xs`, `sm`, `md`, `lg`...), `AppRadius`, `AppDurations`. Se evitan los "números mágicos".
- Los valores concretos (semillas `#1B5E3A` y `#B71C1C`, roles de `ColorScheme`, extensión `GameColors`, escala tipográfica y tokens) están en el DV, secciones 2 y 3. Con el tema centralizado, cambiarlos no implica tocar pantallas.

## 11.2 Responsive y accesibilidad

- Layouts con `Expanded`/`Flexible`, `LayoutBuilder` y `SafeArea`; se prueban en pantallas pequeñas para evitar *overflows*.
- Zonas táctiles de al menos 48 dp, contraste suficiente y `Semantics` en iconos sin texto (por ejemplo, el icono de corrección y el lápiz de puntuaciones editadas).
- Soporte de **escalado de texto** del sistema: la lista de clasificación y el desglose compacto se prueban con tamaños grandes.

## 11.3 Localización

- Todos los textos en `lib/l10n/app_es.arb`, accedidos con `AppLocalizations.of(context)`. Ningún texto literal en los widgets.
- **Decisión: la app es solo en español.** Se mantiene la infraestructura de ARB por ser la práctica recomendada (textos fuera del código); añadir un idioma en el futuro solo requeriría un fichero ARB nuevo.
- Los mensajes de error de `Failure` se traducen en la UI (un `switch` exhaustivo), no en `domain` ni en `data`.

# 12. Dependencias

> Versiones: usar la última estable de pub.dev con `^` y comprobar compatibilidad antes de crear el proyecto (ver aviso en la sección 1). La columna "Fase" sigue el plan de DF 9.

## 12.1 De ejecución (`dependencies`)

| Paquete | Uso | Fase |
|---|---|---|
| `material_ui` | Componentes y tema Material 3. Desde Flutter 3.50 es un paquete aparte del framework (sustituye a `package:flutter/material.dart`) | 1 |
| `flutter_riverpod`, `riverpod_annotation` | Estado e inyección de dependencias | 1 |
| `go_router` | Navegación y redirects | 1 |
| `freezed_annotation`, `json_annotation` | Anotaciones de modelos inmutables y JSON | 1 |
| `firebase_core` | Inicialización de Firebase | 1 |
| `cloud_firestore` | Base de datos en tiempo real | 1 |
| `firebase_auth` | Autenticación anónima | 1 |
| `shared_preferences` | Guardar la última partida y hueco para la reconexión | 1 |
| `flutter_localizations` (SDK), `intl` | Localización y formato | 1 |
| `mobile_scanner` | Lectura de QR al unirse | 1 |
| `qr_flutter` | Generar el QR de invitación | 1 |
| `share_plus` | Compartir código y enlace por WhatsApp (menú del sistema) | 1 |
| `wakelock_plus` | Pantalla encendida en el lobby para el arranque automático (DF 5.4) | 1 |
| `camera` | Vista previa y flujo de imágenes para el escáner | 2 |
| `tflite_flutter` | Inferencia TFLite en el móvil | 2 |
| `image` | Conversión y preprocesado de fotogramas (si es necesario) | 2 |
| `permission_handler` | Solicitud y estado del permiso de cámara (opcional) | 2 |
| `firebase_app_check` | Que solo la app auténtica hable con Firebase (DF 8) | 7 |

> **Pendiente de verificar en la fase 2:** mantenimiento y compatibilidad de `tflite_flutter` con la versión de Flutter y Android/iOS objetivo. Si no es adecuada, la interfaz `CardDetector` permite cambiar de plugin sin tocar el resto.

## 12.2 De desarrollo (`dev_dependencies`)

| Paquete | Uso |
|---|---|
| `build_runner` | Ejecuta la generación de código |
| `freezed`, `json_serializable` | Generadores de modelos |
| `riverpod_generator` | Generador de providers |
| `riverpod_lint` | Lints específicos de Riverpod. Desde la 3.x es un plugin de `analysis_server_plugin`: se activa solo en `plugins:` de `analysis_options.yaml` (no va en `pubspec.yaml`) y ya no necesita `custom_lint` |
| `flutter_lints` (mínimo) o `very_good_analysis` (más estricto) | Reglas de análisis estático |
| `flutter_test`, `integration_test` (SDK) | Pruebas de widgets e integración |
| `mocktail` | Dobles de prueba sin generación de código |
| `fake_cloud_firestore` | Firestore en memoria para pruebas de datos |

## 12.3 Decisiones sobre lo que NO se añade

| Paquete | Motivo |
|---|---|
| `get_it` / `injectable` | Riverpod ya cubre la inyección de dependencias |
| `provider`, `bloc` | Un solo gestor de estado en todo el proyecto |
| `dartz` / `fpdart` | Los errores se modelan con `Failure` `sealed` y `AsyncValue`; evita otra abstracción |
| `Cloud Functions`, `Cloud Storage` | Fuera del plan Spark o innecesarios (DF 3.1, 7) |
| `firebase_dynamic_links` | Discontinuado (DF 12.7) |

# 13. Buenas prácticas adoptadas

Cada práctica indica **cómo se aplica en este proyecto** y **cómo se verifica**.

## 13.1 Estructura y organización

| Práctica | Aplicación | Verificación |
|---|---|---|
| Organizar **por feature**, no por tipo de archivo | `features/<feature>/{domain,data,presentation}` (sección 4) | Revisión de PR |
| Separar UI de lógica | Los widgets no llaman a Firestore ni a APIs; usan casos de uso vía providers | Regla 2 de la sección 3.1; revisión |
| Lo compartido, a un sitio compartido | `shared/widgets`, `core/`, `game/` | Revisión |
| Imports absolutos (`package:`) y un archivo por clase pública | Todo el código | Lint `always_use_package_imports` |
| Nombres en `snake_case` para archivos y `UpperCamelCase` para clases | Todo el código | `flutter analyze` |

## 13.2 Widgets

| Práctica | Aplicación | Verificación |
|---|---|---|
| Widgets en clases, no en métodos `_build...` | Todos los widgets reutilizables | Revisión |
| Usar **`const`** siempre que se pueda | Constructores y widgets estáticos | Lints `prefer_const_constructors`, `prefer_const_declarations` |
| `build` pequeños y sin trabajo pesado | Divisiones indicadas en la sección 6 | Revisión; DevTools |
| `StatelessWidget` por defecto; `StatefulWidget` solo para estado efímero | `TextEditingController`, animaciones | Revisión |
| Liberar recursos en `dispose()` | Controladores de texto, cámara, suscripciones | Revisión; pruebas de widget |
| `ListView.builder` en listas | Clasificación y listas de cartas | Revisión |
| `Key` donde la identidad importe | Filas de clasificación (`ValueKey(playerSlot)`) | Revisión |
| Efectos secundarios fuera de `build` | `ref.listen`, callbacks | Revisión; lint de Riverpod |

## 13.3 Estado

| Práctica | Aplicación | Verificación |
|---|---|---|
| **Un solo gestor de estado**, usado de forma coherente | Riverpod en toda la app | Revisión |
| `setState` solo para estado local | Estado de un único widget | Revisión |
| Estado **inmutable** | Modelos `freezed` | Compilación |
| Estados `loading / error / data / empty` explícitos en cada pantalla | `AsyncValue` + `AsyncValueView` | Revisión; pruebas de widget |
| `ref.watch` en `build`, `ref.read` en callbacks, `ref.listen` para efectos | Todos los widgets `Consumer` | `riverpod_lint` |
| `select` para observar solo lo necesario | `StandingsPreview`, indicadores de "ya apuntó" | Revisión; DevTools |

## 13.4 Datos y dominio

| Práctica | Aplicación | Verificación |
|---|---|---|
| Dominio en Dart puro | Sin imports de Flutter/Firebase/Riverpod en `domain` | Revisión; se puede automatizar con un script en CI |
| DTO separados de entidades | `data/models` + mapeadores | Revisión |
| Errores tipados | `Failure` `sealed` + traducción en repositorios | Pruebas de repositorios |
| **Inyección de dependencias** por constructor y providers | Repositorios e interfaces | Pruebas con `overrides` |
| Lógica de negocio en clases puras | `StandingsCalculator`, `StabilityTracker`, `InviteCodeGenerator` | Pruebas unitarias |
| Null safety estricto; evitar `dynamic` y `!` | Todo el código | `analysis_options.yaml` |
| Usar las características de Dart 3 (enums, `sealed`, `switch` expresión) | Dominio y UI | Revisión |

## 13.5 Navegación, tema y localización

| Práctica | Aplicación | Verificación |
|---|---|---|
| Rutas declarativas, como constantes | `go_router` + `routes.dart` (sección 7.2) | Revisión |
| Estilos solo desde `ThemeData` y tokens | Sin colores/tamaños sueltos | Revisión; lint personalizado opcional |
| Sin textos literales en widgets | ARB + `AppLocalizations` | Revisión |
| Responsive y accesible | Sección 11.2 | Pruebas manuales; pruebas de widget con texto grande |

## 13.6 Rendimiento

| Práctica | Aplicación |
|---|---|
| Un listener por colección y partida, compartido | Providers `autoDispose` con `keepAlive` solo cuando haga falta |
| Inferencia fuera del hilo de UI y descarte de fotogramas | Sección 10.2 |
| `RepaintBoundary` alrededor de la cámara y del `CustomPainter` | `DetectionOverlay` |
| No hacer trabajo pesado en `build` | Cálculos derivados en providers, no en widgets |
| Medir antes de optimizar | Flutter DevTools (rebuilds, jank) |

## 13.7 Calidad y proceso

| Práctica | Aplicación |
|---|---|
| Linter estricto y formato automático | `flutter analyze` y `dart format` en CI |
| Código generado fuera del control de versiones | `.gitignore` de `*.g.dart` y `*.freezed.dart`; CI ejecuta `dart run build_runner build` |
| Reglas de Firestore versionadas y probadas | `firestore.rules` + emulador |
| Commits pequeños y ramas por feature | Flujo Git del proyecto |
| Secretos fuera del repo | Nunca se suben claves de firma (`*.jks`, `key.properties`), cuentas de servicio ni `.env`. Los ficheros de configuración de Firebase (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) identifican el proyecto pero no son secretos: la protección real son las reglas de Firestore y App Check |

# 14. Pruebas, repositorio y CI

## 14.1 Estrategia de pruebas

| Nivel | Qué se prueba | Herramientas |
|---|---|---|
| **Unitarias** (dominio) | `StandingsCalculator` (bonos fijos e incrementales, cierres, empates, jugadores eliminados), `StabilityTracker`, `InviteCodeGenerator`, `CardLabelMapper`, casos de uso | `flutter_test`, `mocktail` |
| **Datos** | Mapeadores DTO ↔ entidad, repositorios con Firestore falso, traducción de errores | `fake_cloud_firestore` |
| **Reglas de Firestore** | Permisos de DF 8 con los cambios de la sección 8.4: solo el anfitrión inicia, repite, cambia `expectedPlayers`, elimina jugadores y apunta por otros; cualquier jugador avanza la ronda solo si existen las puntuaciones de `activeSlots`; solo la ronda en curso y la anterior se corrigen; `edits` inmutable. Incluye el **envío simultáneo** de los dos últimos jugadores | Emulador de Firebase |
| **Widgets** | Widgets dumb con sus parámetros; pantallas con `ProviderScope(overrides: [...])` y repositorios falsos; estados loading/error/data | `flutter_test` |
| **Integración** | Flujos críticos: crear → unirse → lobby → puntuar → avanzar ronda → resumen → repetir | `integration_test` + emulador |
| **Manuales** | Cámara y rendimiento en móviles reales, incluida la gama baja (fase 6 de DF) | Dispositivos físicos |

Prioridad: **cálculo de puntuación y reglas de seguridad**, porque un error ahí rompe la partida de todos los jugadores.

**CI mínimo:** `dart format --set-exit-if-changed`, `dart run build_runner build`, `flutter analyze`, `flutter test`.

## 14.2 Repositorio en GitHub y CI

**Repositorio**

- Un único repositorio en GitHub para toda la app: **https://github.com/Iniclive/Continental-Score**. **Es público y está bajo AGPL-3.0** (sección 18).
- **Se versiona:** `LICENSE`, `lib/`, `test/`, `integration_test/`, `ml/` (scripts y configuración de entrenamiento, sin imágenes del dataset), `assets/` (incluido el modelo `.tflite`; si crece mucho, valorar Git LFS), `android/`, `ios/`, `firestore.rules`, `firestore.indexes.json`, `firebase.json` y `pubspec.lock` (es una aplicación, no una librería). Cada versión enviada a una tienda se marca con una **etiqueta Git** (18.3).
- **No se versiona** (`.gitignore`): `*.g.dart`, `*.freezed.dart`, `build/`, `.dart_tool/`, claves de firma (`*.jks`, `*.keystore`, `key.properties`), cuentas de servicio y ficheros `.env`.
- Un `README` con el arranque: `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `flutterfire configure` y cómo lanzar los emuladores.

**Flujo de trabajo**

- `main` siempre en estado estable. Ramas cortas por tarea (`feature/lobby`, `fix/empates`) y **pull request** hacia `main`, incluso trabajando en solitario, para que pase la CI antes de integrar. Conviene proteger `main` exigiendo la CI en verde.
- Mensajes de commit con convención (`feat:`, `fix:`, `test:`, `docs:`, `refactor:`).
- Un *milestone* por fase del plan (sección 15) y *issues* por feature.

**Integración continua (GitHub Actions)**

```yaml
name: CI
on:
  pull_request:
  push:
    branches: [main]
jobs:
  checks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: dart format --output=none --set-exit-if-changed .
      - run: flutter analyze
      - run: flutter test
```

> Comprobar las versiones vigentes de las *actions* y fijar la versión de Flutter para que la CI sea reproducible.

**Más adelante**

- Un trabajo adicional con el **emulador de Firebase** para las pruebas de reglas y de envíos simultáneos (necesita Node y `firebase-tools`).
- Compilación de Android en CI. La de iOS requiere un runner de macOS, con más coste, y se deja para la fase 7.
- Las claves de firma y credenciales de publicación, si se automatiza, se guardan en **GitHub Secrets**, nunca en el repositorio.

# 15. Plan por fases (alineado con DF 9)

| Fase | Trabajo en Flutter |
|---|---|
| 0. Alcance | Este documento y el diseño funcional |
| 1. App base | Crear el repositorio en GitHub con CI (14.2), crear proyecto, `flutterfire configure`, `core/` (tema, router, errores), `session`, `game` (dominio y Firestore), `setup`, `join`, `lobby`, `scoreboard`, `scoring` con **entrada manual**, `corrections`, `results`. Pruebas de dominio y reglas |
| 2. Viabilidad de visión | Proyecto mínimo aparte con `camera` + `tflite_flutter` + modelo público; medir fotogramas por segundo, solapamientos y riesgos de DF 6.3. Define la interfaz `CardDetector` en la práctica. **Aquí se decide el plugin TFLite definitivo** (criterios en 16.2) |
| 3-4. Dataset y entrenamiento | Fuera de Flutter, con el flujo de la sección 19 (vast.ai o Colab); se exporta el `.tflite` y se copia a `assets/models/` |
| 5. Integración del escaneo | Feature `card_detection` completa, `ScannerView`, `DetectionOverlay`, `ConfirmHandScreen` compartida con la entrada manual. **Obligatoria antes de publicar la v1**, aunque el modelo no esté optimizado (DF 12) |
| 6. Pruebas reales | Ajustes de rendimiento y de umbrales de estabilidad |
| 7. Publicación | `firebase_app_check`, política de privacidad, iconos, firma, fichas de tienda |

**Orden recomendado dentro de la fase 1:** modelos y `StandingsCalculator` (con pruebas) → repositorios con Firestore y emulador → `setup`/`join`/`lobby` → `scoreboard` y puntuación manual → corrección → resumen.

# 16. Decisiones cerradas y puntos pendientes

## 16.1 Cerradas en esta revisión (v1.0)

| Tema | Decisión | Dónde se refleja |
|---|---|---|
| Avance de ronda | Lo ejecuta el **último jugador que envía su puntuación**: al enviar, se comprueba si queda alguien pendiente y, si no, se pasa a la siguiente ronda (o se finaliza la partida) en la misma transacción. Ya no depende del móvil del anfitrión | 2, 8.3, 8.4, 17 |
| Idioma | **Solo español** | 2, 11.3 |
| Empates | Los empatados comparten posición y se **salta** la siguiente (1, 2, 2, 4) | 6.3, 9.2 |
| Plugin TFLite | Se decide en la **fase 2**, con los criterios de 16.2 | 12.1, 15, 16.2 |
| Deep links | **Más adelante**, fuera de la v1 | 7.2 |
| Control de versiones | Proyecto en un **repositorio de GitHub**, con CI en GitHub Actions | 14.2 |
| Visibilidad y licencia | Repositorio **público** y todo el proyecto bajo **AGPL-3.0** | 18 |
| Modelo de detección | Entrenamiento con **Ultralytics YOLO**, aceptado por ser un proyecto personal, gratuito y abierto | 18, 19 |
| Exportación | A **LiteRT/TFLite** (`format=litert`, o `tflite` en versiones antiguas de Ultralytics) | 19.5 |
| Código generado | Se mantiene **fuera de Git** (decisión por defecto, reversible sin otro impacto) | 2, 13.7, 14.2 |
| Creación de partida (v1.2) | **2 pantallas**: valores de cartas; y nombre, jugadores (2-8), rondas (7 por defecto) y bono (sin bono, fijo o incremental) | 6.3, 9.1 |
| Propuestas DF 12 (v1.2) | **Aceptadas**: arranque automático, corrección desde el resumen final, unión con un toque a la revancha y aviso de corrección ajena | 6.3, 8.4, 12.1 |
| Escáner en la v1 (v1.2) | **Se publica implementado** (cámara, `CardDetector`, overlay, captura automática y `ConfirmHandScreen`), aunque el modelo no esté optimizado. Mejorar el modelo solo cambia `assets/models/` | 10, 15 |
| Jugador eliminado (v1.2) | Se conserva como "Retirado": al final, sin posición y fuera de `ComputeWinnersUseCase` | 9.2 |
| Correcciones (v1.2) | Ronda en curso (si ya se envió) y anterior; cada jugador la suya, el anfitrión la de cualquiera | 6.3, 8.4 |
| Jugador ausente (v1.2) | El anfitrión apunta por él o lo elimina (`activeSlots`) | 6.3, 8.2, 8.4 |
| Jugadores en el lobby (v1.2) | Solo el anfitrión sube o baja `expectedPlayers` | 6.3, 8.4 |

## 16.2 Pendientes que se resolverán durante el desarrollo

1. **Versiones mínimas (`minSdk` de Android y versión mínima de iOS):** se fijarán **según las importaciones**. Criterio: al añadir los paquetes de las fases 1 y 2 (`firebase_*`, `mobile_scanner`, `camera`, `tflite_flutter`), se toma el **mayor mínimo exigido** por cualquiera de ellos y se documenta en el `README`.
2. **Plugin TFLite definitivo (fase 2):** criterios de elección: mantenimiento activo, compatibilidad con la versión de Flutter y las plataformas objetivo, ejecución en isolate, rendimiento aceptable en gama media (DF 6.2: 5-15 fps) y licencia compatible con publicar la app. La interfaz `CardDetector` permite cambiarlo sin tocar el resto.
3. **Nombre de la aplicación e identificadores** (`applicationId` / `bundle id`): el nombre provisional es **"Continental Score"**, como el repositorio de GitHub; el definitivo y los identificadores se dejan para más adelante. Hay que tener en cuenta que `flutterfire configure` registra las apps de Firebase con esos identificadores. Si se empieza antes de decidirlos, se usa uno **provisional**, sabiendo que cambiarlo después implica registrar de nuevo las apps en Firebase y volver a ejecutar `flutterfire configure`.
4. **Riesgo residual de la App Store con la AGPL** (18.4): aceptado. Si Apple o Ultralytics plantean una objeción, se sustituye el modelo (19.10).
5. **Límite práctico de jugadores:** el máximo funcional es **8** (DF v0.2). Hay que validar en el emulador que las reglas del avance de ronda caben en el límite de accesos a documentos por petición con 8 jugadores (sección 8.4); si no, se usa el contador `submittedCount`.
6. **Orden de los contratos por defecto:** confirmado (DF 4.4, empieza por "dos tríos"); vive solo en `DefaultRounds`.

# 17. Cambios que este documento introduce sobre el diseño funcional

**Estado: incorporados al DF v0.2** (27 de noviembre de 2026). Se conserva la lista como registro:

- **DF 7 (cálculo de totales):** donde dice que "el anfitrión avanza `currentRound`", pasa a: el último jugador en enviar su puntuación avanza la ronda (o finaliza la partida) en la misma transacción que guarda su puntuación.
- **DF 8 (seguridad):** la regla "edición de la partida (estado, ronda actual): solo el anfitrión" se divide. El anfitrión inicia y repite la partida. Cualquier jugador de la partida puede avanzar `currentRound` o finalizarla, solo si existen las puntuaciones de todos los jugadores de esa ronda.
- **DF 5.5 y 5.9 (marcador y resumen):** las posiciones siguen el criterio 1, 2, 2, 4 en caso de empate, y el mensaje del ganador muestra a todos los empatados en la primera posición.
- **DF 12 (puntos abiertos):** "tratamiento exacto de empates" queda cerrado.
- **DF 12.3 (arranque automático):** sigue dependiendo de que el anfitrión tenga la app abierta en el lobby, pero **solo para iniciar**, ya no para avanzar de ronda.
- **DF 12.7 (deep links):** confirmado para más adelante.
- **DF 6.3 (licencia del modelo):** decidido. Proyecto abierto bajo AGPL-3.0 y entrenamiento con Ultralytics YOLO (sección 18).
- **DF 6.1 y 9 (fases 3 y 4):** el entrenamiento se hace con Ultralytics YOLO y se exporta a LiteRT/TFLite, con el flujo de la sección 19. El detector es una única red de 14 clases.

# 18. Licencia del proyecto y publicación en tiendas

> Esta sección recoge información consultada en noviembre de 2026 y una decisión del autor. **No es asesoramiento legal.** Las condiciones de licencia pueden cambiar: hay que releer las páginas citadas al final antes de cada publicación importante.

## 18.1 Decisión

- **Proyecto personal, gratuito y sin compras dentro de la app.** Se publica en las tiendas solo para facilitar la descarga.
- **Repositorio público en GitHub con todo el proyecto bajo AGPL-3.0.**
- El detector de cartas se entrena con **Ultralytics YOLO** (AGPL-3.0), con el flujo de la sección 19.
- Con esto se cierra el punto de licencia del modelo (DF 6.3) y la visibilidad del repositorio (16.2).

## 18.2 Fundamento

| Hecho | Consecuencia |
|---|---|
| La licencia gratuita de Ultralytics (AGPL-3.0) cubre, entre otros, proyectos personales y de aprendizaje y aplicaciones de código abierto con todo el código publicado | Un proyecto personal, gratuito y abierto encaja y **no necesita licencia Enterprise** |
| La licencia Enterprise es la que permite usar YOLO **sin** abrir todo el proyecto (productos o servicios comerciales, uso cerrado) | No aplica mientras el proyecto sea abierto |
| Los modelos entrenados con el código de Ultralytics, incluidos los **afinados a partir de pesos preentrenados con un dataset propio**, se consideran obras derivadas bajo AGPL-3.0 | El `best.pt` y el `.tflite` exportado quedan bajo AGPL-3.0. Cambiar de formato (ncnn, ONNX, TFLite) no cambia esto |
| Cumplir la AGPL implica publicar el código completo de la obra derivada: la aplicación, las modificaciones, los scripts, la configuración y los pesos del modelo | Se publica todo el repositorio, incluido `ml/` y los pesos (18.3) |

## 18.3 Obligaciones y cómo se cumplen

| # | Obligación o práctica | Cómo se cumple |
|---|---|---|
| 1 | Licencia visible | Archivo `LICENSE` (AGPL-3.0) en la raíz y mención en el `README` |
| 2 | Publicar todo el código | App, `ml/` (scripts y configuración de entrenamiento), reglas de Firestore y configuración. Las claves de firma, cuentas de servicio y `.env` **no se publican** |
| 3 | Publicar los pesos | `best.pt` y el `.tflite` exportado, en el repositorio o en *GitHub Releases* |
| 4 | El código publicado corresponde a lo que hay en las tiendas | Cada versión enviada a una tienda lleva una **etiqueta Git** (`v1.0.0`) con el código exacto |
| 5 | Atribución | `README` y pantalla "Acerca de" de la app, con enlace al repositorio y a la licencia, y mención a Ultralytics YOLO. Usar `showLicensePage` de Flutter para listar las licencias de las dependencias |
| 6 | Compatibilidad de dependencias | Antes de publicar, revisar que las licencias de los paquetes son compatibles con AGPL-3.0. Los paquetes Apache-2.0, MIT y BSD lo son, según el criterio habitual; revisar con cuidado los SDK nativos de Firebase y cualquier paquete con licencia propia |
| 7 | Datasets | Registrar licencia y atribución de cada dataset usado. CC BY 4.0 exige atribución; el dominio público no |
| 8 | Sin componentes propietarios en el repositorio | Se revisa en la lista de comprobación de la fase 7 |

## 18.4 Riesgo residual: App Store

- La AGPL y las condiciones de la App Store de Apple han generado fricciones históricas: el caso de VLC (retirada de la App Store tras la queja de un colaborador) y la objeción de la FSF.
- Hay aplicaciones AGPL en la App Store, por ejemplo Signal para iOS. Pero **Signal, titular de sus derechos, autorizó explícitamente en 2016 la distribución en la App Store** de las apps que cumplen la licencia. No se ha encontrado una autorización equivalente de Ultralytics.
- **Valoración:** para una app pequeña, gratuita y de código abierto, el riesgo práctico se considera bajo, pero no es cero. **Se acepta.** Las objeciones encontradas son específicas de la tienda de Apple.

**Mitigaciones**

1. **Android:** la app puede distribuirse además por Google Play y mediante el APK en *GitHub Releases*.
2. **Modelo intercambiable:** el detector está detrás de `CardDetector`. Si Apple o Ultralytics plantearan una objeción, se sustituye el modelo por uno de licencia permisiva (19.10) sin tocar UI ni dominio.
3. **Lo que no se mitiga:** una eventual retirada de la app de la tienda. En ese caso se publicaría una nueva versión con el modelo sustituido.

## 18.5 Fuentes consultadas

- Licencias de Ultralytics: `https://www.ultralytics.com/license` y `https://www.ultralytics.com/licensing`
- Aclaración de su equipo sobre modelos afinados: `https://github.com/ultralytics/ultralytics/issues/2129`
- Autorización de Signal para la App Store: `https://signal.org/blog/license-update/`

# 19. Anexo: pipeline de entrenamiento y exportación a TFLite

Flujo de referencia basado en el ejemplo aportado (proyecto HANPR: Python + CUDA + YOLOv8 + LabelMe, con GPU alquilada en vast.ai), adaptado a este proyecto: **una sola red de 14 clases** y **exportación a TFLite/LiteRT** en lugar de ncnn. Se ejecuta en las fases 3 y 4 del plan (sección 15) y se prueba antes, de forma reducida, en la fase 2.

## 19.1 Visión general

```
fotos de manos ──▶ LabelMe (rectángulos) ──▶ conversión a formato YOLO ──▶ dataset (train/val/test)
      ──▶ entrenamiento (vast.ai o Colab) ──▶ best.pt ──▶ exportación LiteRT/TFLite ──▶ best.tflite
      ──▶ validación en Python ──▶ assets/models/ ──▶ prueba en el prototipo Flutter (CardDetector)
```

## 19.2 Versión de Ultralytics y formato de exportación

La exportación a TFLite **ha cambiado** en la documentación de Ultralytics y afecta a cómo se programa el lector en Dart:

| | Ultralytics ≤ 8.4.82 (el ejemplo usaba 8.4.23) | Ultralytics ≥ 8.4.83 |
|---|---|---|
| Argumento de formato | `format=tflite` | `format=litert` (`tflite` pasa a ser un nombre obsoleto que avisa y exporta LiteRT) |
| Conversión | `onnx2tf`, a través de ONNX y SavedModel | `litert-torch`, directamente desde PyTorch |
| Entrada del modelo | Imagen **NHWC** (canales al final) | Imagen **NCHW** (canales primero), RGB, float32 normalizado a 0-1 |
| Nombres de las salidas | `Identity`, `Identity_1`... | `output_0`, `output_1`... |
| Instalación | `pip install "ultralytics[export]"` | `pip install "ultralytics[export-litert]"` |

**Reglas que se derivan:**

1. **Fijar la versión de Ultralytics** en `ml/requirements.txt` (`ultralytics==X.Y.Z`) y anotarla junto al modelo (19.7).
2. **No fijar en el código Dart el orden de los canales ni los nombres de los tensores:** se leen del modelo en tiempo de carga (19.7).
3. Si cambia la versión, se vuelven a ejecutar las pruebas de referencia (19.6).

## 19.3 Dataset y anotación

**Clases (14):** `2, 3, 4, 5, 6, 7, 8, 9, 10, J, Q, K, A, JOKER`. El palo no se anota (DF 4.1). El **orden de las clases** en `data.yaml` fija el índice que devuelve el modelo y es el que usa `CardLabelMapper`.

```yaml
# ml/dataset/data.yaml
path: ml/dataset
train: images/train
val: images/val
test: images/test
names:
  0: "2"
  1: "3"
  # ...
  8: "10"
  9: "J"
  10: "Q"
  11: "K"
  12: "A"
  13: "JOKER"
```

**Origen de las imágenes**

- **Base pública (para empezar):** un dataset de 52 clases de dominio público (por ejemplo, el de Augmented Startups en Roboflow Universe), con las clases reasignadas a 14 valores (se descarta el palo) mediante un script. No incluye comodines.
- **Fotos propias (imprescindibles):** tus barajas, **comodines**, dos barajas mezcladas, luz y mesas variadas, cartas solapadas en fila y en abanico (DF 9, fase 3: 200-500 fotos, ampliadas con los fallos detectados). Los modelos entrenados solo con imágenes sintéticas rinden peor con imágenes reales.

**Anotación con LabelMe**

- Rectángulos con la etiqueta de la clase.
- **Granularidad de la caja:** una caja por carta sobre su parte **visible** (en cartas solapadas, la zona del índice). Es una decisión provisional que se confirma en la fase 2 con pruebas, porque determina el riesgo de **cartas contadas dos veces** (DF 6.3).
- Conversión de LabelMe a formato YOLO con el script que ya usas, guardado en `ml/scripts/`.

**Reparto en train/val/test**

- Repartir **por sesión de fotos** (mano, mesa, día), no foto a foto. Si fotos casi idénticas de la misma mano caen en conjuntos distintos, las métricas salen infladas.
- El conjunto de **test** se compone solo de fotos reales y nunca se usa para ajustar.

## 19.4 Entrenamiento

Mismos pasos del flujo de referencia, con estos cambios:

| Paso | Contenido |
|---|---|
| 1. Máquina | vast.ai o Colab. Un modelo *nano* con 14 clases no requiere una GPU de gama alta; una más modesta basta |
| 2. Subir | `dataset.zip` y descomprimir |
| 3. Verificar GPU | `nvidia-smi -L` |
| 4. Instalar PyTorch | Comando de pytorch.org para la versión de CUDA de la máquina |
| 5. Instalar Ultralytics | `pip install "ultralytics==X.Y.Z"` (versión fijada) |
| 6. Entrenar | Comando de abajo |
| 7. Validar | `yolo val` y revisión por clase (19.9) |

```bash
yolo task=detect mode=train model=yolov8n.pt data=ml/dataset/data.yaml \
     epochs=300 imgsz=640 device=0 project=ml/runs name=cards_v1 \
     fliplr=0 flipud=0 erasing=0 mixup=0.15
```

**Notas**

- **Modelo de partida:** `yolov8n.pt` es el del flujo de referencia. Si está disponible, valorar un modelo más reciente (por ejemplo `yolo26n.pt`), cuya exportación puede incluir una cabeza sin NMS, lo que simplifica el código de Dart (19.7). Se decide en la fase 2 comparando ambos.
- **Parámetros:** son un punto de partida tomado de la configuración de "números" del ejemplo: **sin volteo horizontal** (`fliplr=0`, para no espejar cifras y letras), sin borrado aleatorio (`erasing=0`, que puede tapar el índice de la carta) y *mixup* moderado. Hay que ajustarlos con las métricas de validación. Valorar también rotación y perspectiva ligeras.
- `imgsz=640`: las cartas solapadas muestran poca superficie. Si el rendimiento en móvil no es suficiente, probar `imgsz` menor y comparar la precisión (la entrada del móvil debe coincidir con la de la exportación).

## 19.5 Exportación a TFLite/LiteRT

Versión ≥ 8.4.83:

```bash
pip install "ultralytics[export-litert]"
yolo export model=ml/runs/cards_v1/weights/best.pt format=litert imgsz=640
```

Versión ≤ 8.4.82:

```bash
pip install "ultralytics[export]"
yolo export model=ml/runs/cards_v1/weights/best.pt format=tflite imgsz=640
```

**Variantes de precisión (≥ 8.4.83)**

| Variante | Argumento | Cuándo usarla |
|---|---|---|
| FP32 (por defecto) | *(ninguno)* | Referencia de precisión; imprescindible si se prueba CompiledModel con GPU de `flutter_litert` (solo float32) |
| FP16 | `quantize=16` | Reduce tamaño a la mitad; validar la precisión |
| INT8 dinámico | `quantize="w8a32"` | Pesos en INT8 y activaciones FP32; **no necesita imágenes de calibración** |
| INT8 estático | `quantize=8 data=ml/dataset/data.yaml fraction=0.1` | Más rápido en CPU; **necesita calibración** con imágenes representativas. Es la más delicada para la precisión |

- Se genera un único `.tflite` junto a los pesos (`best.tflite`, `best_w8a32.tflite`, `best_int8.tflite`). Revisar el nombre exacto generado.
- En versiones ≤ 8.4.82 las variantes se piden con `half=True` o `int8=True` (este último con `data=`), y el resultado suele quedar en una carpeta `best_saved_model/`.
- `nms=False` solicita la **cabeza sin NMS** en los modelos que la soportan y solo en exportaciones FP32 y `w8a32`.
- **Criterio de elección:** se exportan al menos FP32 y una cuantizada, y se compara en el prototipo (fotogramas por segundo, precisión) con cada plugin (16.2).

## 19.6 Validación fuera de Flutter

Antes de tocar la app, para separar errores del modelo de errores de integración:

```python
from ultralytics import YOLO
m = YOLO("best.tflite")   # Ultralytics carga el .tflite exportado
r = m.predict("fotos_test/mano_01.jpg", imgsz=640, conf=0.25)[0]
print([(r.names[int(c)], round(float(s), 2)) for c, s in zip(r.boxes.cls, r.boxes.conf)])
```

```python
from ai_edge_litert.interpreter import Interpreter
it = Interpreter(model_path="best.tflite"); it.allocate_tensors()
print(it.get_input_details()[0]["shape"], it.get_input_details()[0]["dtype"])
for o in it.get_output_details():
    print(o["name"], o["shape"], o["dtype"])
```

- Comparar las detecciones del `.tflite` con las del `best.pt` en las mismas fotos: deben ser prácticamente iguales. Si no, el problema está en la exportación o la cuantización.
- Guardar de 5 a 10 **fotos de referencia con sus detecciones esperadas** (`ml/fixtures/`). Servirán de prueba de integración del detector en Dart (sección 14).

## 19.7 Integración en la app

1. **Archivos:** copiar a `assets/models/` el modelo como `card_detector.tflite`, un `labels.txt` generado a partir del orden de `data.yaml`, y un `MODEL_INFO.md` con la versión de Ultralytics, la fecha, `imgsz`, la cuantización, las métricas y la versión del dataset. Declarar `assets/models/` en `pubspec.yaml`.
2. **Entrada:** el detector lee la forma del tensor de entrada al cargar. Si es `[1, 3, H, W]`, el modelo espera NCHW; si es `[1, H, W, 3]`, NHWC. El preprocesado (letterbox al tamaño del modelo, RGB, valores 0-1) se adapta a ello.
3. **Salida clásica** (`[1, 4+14, N]`; para 640, N = 8400 candidatos, es decir `[1, 18, 8400]`): cada candidato trae 4 valores de caja y 14 puntuaciones de clase. Hay que umbralizar, tomar la mejor clase y aplicar **NMS por clase**.
4. **Salida sin NMS** (por ejemplo `[1, 300, 6]` en los modelos que la ofrecen): ya viene filtrada y solo hay que aplicar el umbral. Confirmar en la documentación de Ultralytics el significado de cada columna.
5. **Coordenadas:** comprobar con las fotos de referencia (19.6) si las cajas salen **normalizadas (0-1)** o en **píxeles** del tamaño de entrada, y deshacer el letterbox y la rotación para dibujarlas en `DetectionOverlay`.
6. **Mapeo de clases:** `CardLabelMapper` convierte el índice o etiqueta del modelo en `CardValue`. Con este modelo de 14 clases la correspondencia es directa; con un modelo público de 52 clases usado solo en el prototipo, también se traduce aquí (`"10H"` → `CardValue.ten`).
7. **Alternativa a evaluar en la fase 2:** el plugin oficial de Ultralytics para Flutter, que ya ofrece inferencia en tiempo real. Al ser el proyecto AGPL no habría conflicto de licencia, pero acopla la app a esa familia de modelos y sustituye parte de la capa `card_detection/data`; hay que sopesarlo frente a `CardDetector` propio.

## 19.8 Reproducibilidad: carpeta `ml/`

```
ml/
├─ README.md                 # cómo reproducir el entrenamiento paso a paso
├─ requirements.txt          # versiones fijadas (ultralytics, torch...)
├─ dataset/
│  └─ data.yaml              # las imágenes pesan: no se versionan (ver abajo)
├─ scripts/
│  ├─ labelme_to_yolo.py
│  ├─ remap_52_to_14.py
│  ├─ split_dataset.py       # reparto por sesión
│  ├─ train.sh
│  ├─ export.sh
│  └─ validate_tflite.py
├─ fixtures/                 # fotos de referencia + detecciones esperadas
└─ runs/                     # salidas de entrenamiento (no se versionan, salvo pesos publicados)
```

- **Dataset:** las imágenes no se suben a Git por su tamaño. Se guardan en un almacenamiento externo con un número de versión y una suma de comprobación anotados en el `README`. Valorar publicarlo (por ejemplo en *GitHub Releases*), respetando las licencias de las imágenes de origen.
- **Pesos:** `best.pt` y el `.tflite` final se publican en el repositorio o en *Releases* (18.3).
- **Máquina alquilada:** al terminar, comprimir y descargar `ml/runs/<nombre>` y **destruir la máquina**, como en el flujo de referencia.

## 19.9 Criterios de aceptación de un modelo

Umbrales **por definir en la fase 2**, con medidas reales:

| Criterio | Cómo se mide |
|---|---|
| Precisión y *recall* por clase en el conjunto de test **real** | `yolo val` y matriz de confusión; atención a las clases con cartas parecidas (6/9, J/Q/K) |
| Detección del **comodín** | Pruebas específicas con fotos de comodines |
| Cartas solapadas y **doble conteo** (DF 6.3) | Manos en fila y en abanico; recuento frente al real |
| Rendimiento en móvil | Fotogramas por segundo y latencia en al menos tres móviles, uno de gama baja (DF 9, fase 6) |
| Tamaño del modelo y de la app | Tamaño del `.tflite` y del paquete final |
| Coincidencia `.pt` frente a `.tflite` | Fotos de referencia (19.6) |
| Trazabilidad y licencias | `MODEL_INFO.md` completo; licencias del dataset registradas (18.3) |

## 19.10 Plan B: modelo de licencia permisiva

Si en algún momento hay que abandonar los modelos de Ultralytics (18.4), el cambio queda confinado a `card_detection/data` y al entrenamiento:

- **YOLOX** (Apache 2.0): mismo tipo de arquitectura, con instalación y entrenamiento por línea de comandos, exportación a ONNX y vías de conversión a LiteRT. Hay que reconvertir y probar el modelo.
- **MediaPipe Model Maker:** reentrena un modelo base con tus datos en formato COCO o Pascal VOC y exporta un `.tflite` con metadatos. Instalación delicada (Python 3.9-3.12, conflictos de dependencias frecuentes).
- En ambos casos hay que **verificar la licencia de los pesos de partida** además de la del código, y adaptar el preprocesado y el decodificador a la nueva salida. El resto de la app no cambia.

## 19.11 Fuentes consultadas

- Exportación a LiteRT: `https://docs.ultralytics.com/integrations/litert`
- Exportación a TFLite y cambio de formato: `https://docs.ultralytics.com/integrations/tflite`
- Modo de exportación: `https://docs.ultralytics.com/modes/export/`
