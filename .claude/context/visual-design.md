---
description: Índice del diseño visual (DV) y del tema, estilos y textos (DT 11). Léelo antes de tocar pantallas, widgets, tema o textos.
---

# Diseño visual: índice operativo

## Color (DV 2)

- **Semillas:** `primarySeed` `#1B5E3A` (verde tapete) y `secondarySeed` `#B71C1C` (rojo carmesí). Material 3 con tema claro y oscuro.
  → [DV 2.1](../../docs/design/visual-design.md#21-colores-base-y-generación-de-esquema) · título: "2.1 Colores base y generación de esquema"
- **Roles de `ColorScheme`:** valor claro/oscuro fijado para cada rol, centralizado en `lib/core/theme/app_theme.dart`. Los widgets solo leen `Theme.of(context).colorScheme`. El modo sigue al sistema (`ThemeMode.system`), sin selector.
  → [DV 2.2](../../docs/design/visual-design.md#22-roles-de-colorscheme-modo-claro-y-modo-oscuro) · título: "2.2 Roles de `ColorScheme` (Modo Claro y Modo Oscuro)"
- **`GameColors`:** `ThemeExtension` en `lib/core/theme/game_colors.dart` con 7 tokens: líder, bono de cierre, guía del escáner (neutra / estable), editado, pendiente y enviado.
  → [DV 2.3](../../docs/design/visual-design.md#23-extensión-semántica-de-juego-gamecolors) · título: "2.3 Extensión semántica de juego (`GameColors`)"
- **Tema en código:** `ColorScheme.fromSeed`, centralizado; prohibidos colores y tamaños de fuente sueltos en widgets. Cambiar valores no toca pantallas. Material se importa de `package:material_ui/material_ui.dart` (DT 12.1).
  → [DT 11.1](../../docs/design/technical-design.md#111-tema) · título: "11.1 Tema"

## Tipografía, tokens e iconos (DV 3)

- **Escala tipográfica:** fuente del sistema; roles de `TextTheme` de `displaySmall` (36 sp) a `labelSmall` (11 sp), cada uno con su uso. Puntuaciones, contadores, temporizadores, códigos y desgloses llevan `FontFeature.tabularFigures()`.
  → [DV 3.1](../../docs/design/visual-design.md#31-escala-tipográfica-texttheme) · título: "3.1 Escala tipográfica (`TextTheme`)"
- **Tokens:** `AppSpacing` (retícula de 4: `xs` 4 · `sm` 8 · `md` 16 · `lg` 24 · `xl` 32), `AppRadius` (`sm` 8 · `md` 12 · `lg` 16 · `sheet` 24 · `full` 999) y `AppDurations` (`fast` 150 · `normal` 250 · `slow` 400 ms) y `AppSizes` (`minTouchTarget` 48 · `primaryButtonHeight` 52). Prohibidos los valores arbitrarios.
  → [DV 3.2](../../docs/design/visual-design.md#32-tokens-de-diseño-coretheme) · título: "3.2 Tokens de diseño (`core/theme/`)"
- **Iconografía:** Material Icons (`rounded`/`outlined` en acciones neutras, `filled` en estados activos). 4 SVG de palos en `assets/icons/`, solo como marca. Tabla de icono por concepto con su etiqueta de `Semantics`.
  → [DV 3.3](../../docs/design/visual-design.md#33-iconografía) · título: "3.3 Iconografía"

## Componentes y estados (DV 4)

- **Jerarquía de acciones:** una primaria por pantalla (`FilledButton` a todo el ancho, 52 dp, `AppRadius.lg`, abajo en `SafeArea`); secundaria `OutlinedButton` o `FilledButton.tonal` (48 dp); terciaria `IconButton` o `TextButton` (48 × 48 dp).
  → [DV 4.1](../../docs/design/visual-design.md#41-jerarquía-de-acciones-en-pantalla) · título: "4.1 Jerarquía de acciones en pantalla"
- **`AsyncValueView<T>`:** toda pantalla conectada muestra carga (indicador + texto), error (icono, mensaje traducido desde `Failure`, Reintentar o Volver) y vacío. Las actualizaciones en tiempo real no vuelven a mostrar la carga completa.
  → [DV 4.2](../../docs/design/visual-design.md#42-estados-globales-asyncvalueviewt) · título: "4.2 Estados globales (`AsyncValueView<T>`)"
- **Responsive, accesibilidad y hápticos:** sin overflow a 360 dp (`Expanded`, `Flexible`, `SingleChildScrollView`); nombre a 2 líneas en `StandingTile`; zonas táctiles de 48 × 48 dp. Hápticos: `mediumImpact` (captura estable), `heavyImpact` (lobby completo), `lightImpact` (+/− cartas).
  → [DV 4.3](../../docs/design/visual-design.md#43-reglas-de-diseño-responsivo-y-accesibilidad) · título: "4.3 Reglas de diseño responsivo y accesibilidad"
- **Escalado de texto y `Semantics`:** probar listas con texto grande; `Semantics` en iconos sin texto.
  → [DT 11.2](../../docs/design/technical-design.md#112-responsive-y-accesibilidad) · título: "11.2 Responsive y accesibilidad"

## Pantallas (DV 5)

Mapa de flujos → [DV 5.1](../../docs/design/visual-design.md#51-mapa-general-de-flujos-y-rutas) · título: "5.1 Mapa general de flujos y rutas"

| Ruta | Pantalla | Maqueta |
|---|---|---|
| `/` | `HomeScreen` | [DV 5.2](../../docs/design/visual-design.md#52-inicio-) · "5.2 Inicio (`/`)" |
| `/create` | `SetupFlowScreen` (2 pasos) | [DV 5.3](../../docs/design/visual-design.md#53-crear-partida-create) · "5.3 Crear partida (`/create`)" |
| `/join`, `/join/:gameId/invite`, `/join/:gameId/name`, `/join/:gameId/reclaim` | `JoinScreen`, `InvitationScreen`, `PlayerNameScreen`, `ReclaimSlotScreen` | [DV 5.4](../../docs/design/visual-design.md#54-unirse-a-partida-join-joingameidinvite-joingameidname-joingameidreclaim) · "5.4 Unirse a partida (…)" |
| `/game/:gameId/lobby` | `LobbyScreen` | [DV 5.5](../../docs/design/visual-design.md#55-lobby--sala-de-espera-gamegameidlobby) · "5.5 Lobby / Sala de espera (`/game/:gameId/lobby`)" |
| `/game/:gameId` | `ScoreboardScreen` | [DV 5.6](../../docs/design/visual-design.md#56-pantalla-de-juego-gamegameid) · "5.6 Pantalla de juego (`/game/:gameId`)" |
| `/game/:gameId/score`, `/game/:gameId/score/confirm` | `ScoringScreen`, `ConfirmHandScreen` | [DV 5.7](../../docs/design/visual-design.md#57-puntuar-escáner-gamegameidscore-y-confirmación-scoreconfirm) · "5.7 Puntuar: Escáner (…) y Confirmación (…)" |
| `/game/:gameId/correct` | `CorrectionScreen` | [DV 5.8](../../docs/design/visual-design.md#58-corrección-de-la-última-ronda-gamegameidcorrect) · "5.8 Corrección de la última ronda (`/game/:gameId/correct`)" |
| `/game/:gameId/results` | `ResultsScreen` | [DV 5.9](../../docs/design/visual-design.md#59-resumen-final-y-repetir-partida-gamegameidresults) · "5.9 Resumen final y repetir partida (`/game/:gameId/results`)" |

- **Widgets de cada pantalla:** qué widget es pantalla, smart o dumb, y dónde vive.
  → [DT 6.3](../../docs/design/technical-design.md#63-mapa-de-widgets-por-pantalla) · título: "6.3 Mapa de widgets por pantalla"
- **Widgets compartidos:** `AppScaffold`, `PrimaryButton`, `SecondaryButton`, `AsyncValueView<T>`, `LoadingView`, `ErrorView`, `EmptyView`, `ConfirmDialog`, `SectionHeader`.
  → [DT 6.4](../../docs/design/technical-design.md#64-widgets-compartidos-sharedwidgets) · título: "6.4 Widgets compartidos (`shared/widgets`)"

## Textos (DV 6, DT 11.3)

- **Catálogo ARB:** claves en inglés camelCase con prefijo de pantalla (`home…`, `setup…`, `join…`, `lobby…`, `game…`, `results…`) o `common…` para los textos compartidos (estados de `AsyncValueView`, `Failure` genéricos), texto en español, placeholders `{…}` y plurales ICU (`scannerLiveCounter`). Reutiliza la clave del catálogo antes de crear otra.
  → [DV 6](../../docs/design/visual-design.md#6-catálogo-base-de-textos-app_esarb) · título: "6. Catálogo base de textos (`app_es.arb`)"
- **Localización:** solo español, en `lib/l10n/app_es.arb` con `AppLocalizations.of(context)`; ningún literal en widgets. Los mensajes de `Failure` se traducen en la UI con un `switch` exhaustivo.
  → [DT 11.3](../../docs/design/technical-design.md#113-localización) · título: "11.3 Localización"

## Pendiente: no decidir sin preguntar

- **Iconos SVG de palos:** DV 3.3 pide 4 SVG en `assets/icons/`, pero no hay archivos ni un paquete para pintarlos en DT 12 (por ejemplo, `flutter_svg`). Decidido: se añaden en la fase 7, Publicación (DT 15), junto con los iconos de la app, y hasta entonces el inicio va sin ellos (DV 5.2). Pregunta antes de añadir el paquete.
- **Paquetes con el Material antiguo:** `mobile_scanner` y `qr_flutter` importan aún `package:flutter/material.dart`. `material_ui` ofrece `MaterialUiCompatibilityBridge` para darles su tema y localización. Aceptado por ahora; hay que resolverlo, como muy tarde, al usar `QrScannerView` (`join`) o `InviteCard` (QR de `setup` y `lobby`).
- **Nombre de la app:** "Continental Score" es provisional ([DT 16.2](../../docs/design/technical-design.md#162-pendientes-que-se-resolverán-durante-el-desarrollo), punto 3); afecta a `appTitle`.
