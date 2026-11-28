---
title: "App de marcador para Continental"
subtitle: "Documento de diseño visual y de pantallas (v1.1)"
date: "27 de noviembre de 2026"
lang: es
---

# 1. Objetivo y alcance del documento

Este documento completa la serie formada por el **Diseño Funcional v0.2 (`functional-design.md`, "DF")** y el **Diseño Técnico Flutter v1.2 (`technical-design.md`, "DT")**, con el código en https://github.com/Iniclive/Continental-Score, estableciendo las especificaciones de interfaz de usuario (UI), sistema de diseño (Material 3) y diagramas de pantallas para garantizar la coherencia visual y funcional durante toda la implementación.

**Qué recoge**

- Sistema de diseño Material 3: identidad cromática inspirada en la baraja francesa, paleta claro/oscuro y colores semánticos de juego (sección 2).
- Escala tipográfica, tokens de diseño (`AppSpacing`, `AppRadius`, `AppDurations`) e iconografía (sección 3).
- Reglas de componentes, estados de interfaz y accesibilidad (sección 4).
- Diagramas estructurales de todas las pantallas y flujos de usuario, incorporando las funcionalidades confirmadas (sección 5).
- Catálogo base de textos y claves de localización `app_es.arb` (sección 6).

---

# 2. Sistema de diseño: Identidad cromática

La estética de la aplicación sigue las guías de **Material 3** (`useMaterial3: true`), tomando como referencia visual los elementos clásicos de una partida de cartas: el **verde del tapete** como color principal, el **rojo carmesí** de los corazones y diamantes como acento secundario, y el tono **marfil/hueso del naipe** para las superficies.

## 2.1 Colores base y generación de esquema

- **Color semilla principal (`primarySeed`):** `#1B5E3A` (Verde tapete profundo).
- **Color semilla secundario (`secondarySeed`):** `#B71C1C` (Rojo carmesí de palo).

## 2.2 Roles de `ColorScheme` (Modo Claro y Modo Oscuro)

Centralizado en `lib/core/theme/app_theme.dart`. Todos los widgets consumen estos tokens mediante `Theme.of(context).colorScheme`.

**Modo de tema (decidido):** la app **sigue al sistema** (`ThemeMode.system`) y no ofrece selector propio: el diseño funcional no contempla una pantalla de ajustes.

| Rol Material 3 | Modo Claro | Modo Oscuro | Uso principal en la app |
|---|---|---|---|
| `primary` | `#1B5E3A` | `#88D6A7` | Botón principal (`FilledButton`), paso activo, selección |
| `onPrimary` | `#FFFFFF` | `#00391E` | Texto e iconos sobre `primary` |
| `primaryContainer` | `#B8F1CC` | `#00522E` | Tarjeta del propio jugador, banner de ganador, chips activos |
| `onPrimaryContainer` | `#002110` | `#B8F1CC` | Texto sobre `primaryContainer` |
| `secondary` | `#B71C1C` | `#FFB4AB` | Insignias de cierre, acentos de cartas rojas, indicadores clave |
| `onSecondary` | `#FFFFFF` | `#690005` | Texto sobre `secondary` |
| `secondaryContainer` | `#FFDAD6` | `#93000A` | Contenedores de aviso de cierre, alertas suaves |
| `onSecondaryContainer` | `#410002` | `#FFDAD6` | Texto sobre `secondaryContainer` |
| `surface` | `#FAF8F5` | `#101512` | Fondo general de pantalla (marfil claro / tapete oscuro) |
| `surfaceContainerLow` | `#F3F0EB` | `#161D19` | Secciones agrupadas, campos de texto |
| `surfaceContainer` | `#ECE8E1` | `#1C2420` | Tarjetas estándar (`Card`), hojas inferiores (`BottomSheet`) |
| `surfaceContainerHigh` | `#E4DFD7` | `#252E29` | Tarjetas elevadas, resumen de ronda, diálogos |
| `onSurface` | `#1A1C19` | `#E2E3DE` | Texto principal (tinta oscura / hueso) |
| `onSurfaceVariant` | `#414942` | `#C1C9C0` | Subtítulos, etiquetas secundarias, contratos de ronda |
| `outline` | `#717971` | `#8B938B` | Bordes de botones secundarios y campos |
| `outlineVariant` | `#C1C9C0` | `#414942` | Divisores entre filas del marcador y desgloses |
| `error` | `#BA1A1A` | `#FFB4AB` | Errores de validación, partida no encontrada/llena |

## 2.3 Extensión semántica de juego (`GameColors`)

Implementada como `ThemeExtension<GameColors>` en `lib/core/theme/game_colors.dart` para estados propios de Continental que exceden los roles estándar de Material 3:

| Token | Modo Claro | Modo Oscuro | Uso semántico |
|---|---|---|---|
| `leaderAccent` | `#B8860B` | `#E5C158` | Icono/insignia del jugador en cabeza (1.ª posición) |
| `cleanCloseBonus` | `#2E7D32` | `#81C784` | Resaltado de puntuación negativa por cierre sin cartas (`-10`, `-20`...) |
| `scannerGuideNeutral` | `#FFFFFF` (70%) | `#FFFFFF` (70%) | Marco guía de cámara buscando cartas |
| `scannerGuideStable` | `#00C853` | `#00E676` | Marco guía de cámara cuando la detección es estable (> 1 s) |
| `editedWarning` | `#ED6C02` | `#FFB74D` | Icono de lápiz y chip de puntuación editada |
| `pendingStatus` | `#717971` | `#8B938B` | Indicador de jugador pendiente de puntuar en la ronda |
| `submittedStatus` | `#1B5E3A` | `#88D6A7` | Indicador de jugador que ya ha apuntado |

---

# 3. Tipografía, tokens e iconografía

## 3.1 Escala tipográfica (`TextTheme`)

Se utiliza la tipografía nativa del sistema (Roboto en Android, SF Pro en iOS) configurada en `TextTheme` de Material 3.

**Regla de figuras tabulares:** Todos los estilos usados para puntuaciones, contadores de jugadores, temporizadores, códigos de invitación y desgloses por ronda aplican `fontFeatureSettings: [FontFeature.tabularFigures()]` para evitar desplazamientos horizontales cuando cambian los dígitos en tiempo real.

| Rol `TextTheme` | Tamaño / Peso | Uso en la interfaz | Tabular (`tnum`) |
|---|---|---|---|
| `displaySmall` | 36 sp / Bold | Puntuación total destacada, código corto de invitación (`ABC234`) | Sí |
| `headlineMedium` | 28 sp / SemiBold | Banner de ganador, contador en directo del escáner (`38 pts`) | Sí |
| `headlineSmall` | 24 sp / SemiBold | Título de pantalla principal, cabecera de ronda (`Ronda 2`) | No |
| `titleLarge` | 20 sp / SemiBold | Contrato de ronda (`Trío y Escalera`), títulos de hoja inferior | No |
| `titleMedium` | 16 sp / SemiBold | Nombre de jugador en el marcador, puntuación de fila, títulos de tarjeta | Sí (en cifras) |
| `titleSmall` | 14 sp / Medium | Subtítulos de paso, etiquetas de sección | No |
| `bodyLarge` | 16 sp / Regular | Textos principales de invitación, mensajes de estado | No |
| `bodyMedium` | 14 sp / Regular | Desglose compacto por rondas (`R1 12 · R2 -10 · R3 25`), historial | Sí |
| `labelLarge` | 14 sp / SemiBold | Texto de botones (`FilledButton`, `OutlinedButton`) | No |
| `labelMedium` | 12 sp / Medium | Chips de estado (`Cerró`, `Editado`), contador `2/4` | Sí |
| `labelSmall` | 11 sp / Medium | Etiquetas auxiliares, marcas de hora en historial (`21:43`) | Sí |

## 3.2 Tokens de diseño (`core/theme/`)

Prohibido el uso de valores numéricos arbitrarios en márgenes, radios o animaciones.

### Espaciado (`AppSpacing`)
Basado en retícula de `4 dp`:
- `xs = 4.0` (separación mínima entre icono y etiqueta)
- `sm = 8.0` (espaciado interno compacto, separación entre chips)
- `md = 16.0` (margen horizontal estándar de pantalla, padding de tarjetas)
- `lg = 24.0` (separación entre bloques principales de pantalla)
- `xl = 32.0` (separación superior/inferior en pantallas de bienvenida o resultados)

### Radios de borde (`AppRadius`)
- `sm = 8.0` (chips de estado, badges, botones pequeños)
- `md = 12.0` (campos de texto, filas de jugador, cajas de detección)
- `lg = 16.0` (tarjetas principales, contenedor de QR, botones de acción primaria)
- `sheet = 24.0` (esquinas superiores de `BottomSheet`)
- `full = 999.0` (indicadores circulares, avatares/posiciones)

### Duraciones (`AppDurations`)
- `fast = Duration(milliseconds: 150)` (microinteracciones, cambio de contador `+ / -`)
- `normal = Duration(milliseconds: 250)` (despliegue de `ExpansionTile`, transiciones de estado)
- `slow = Duration(milliseconds: 400)` (animaciones de entrada, transición de marco de escáner)

### Tamaños (`AppSizes`)
Recogen las medidas mínimas de las secciones 4.1 y 4.3:
- `minTouchTarget = 48.0` (lado mínimo de toda zona táctil y altura mínima de las acciones secundarias y terciarias)
- `primaryButtonHeight = 52.0` (altura mínima de la acción primaria)

## 3.3 Iconografía

- **Librería base:** Material Icons (`Icons.*`), usando variantes `rounded` o `outlined` para acciones neutras y `filled` para estados activos/seleccionados.
- **Recursos vectoriales propios (`assets/icons/`):** 4 iconos SVG sencillos de un solo color (`pica`, `corazon`, `trebol`, `diamante`) utilizados exclusivamente como detalle visual de marca en la pantalla de inicio y encabezados, evitando el uso de ilustraciones de naipes con derechos de autor.

| Concepto funcional | Icono Material | Notas de accesibilidad (`Semantics`) |
|---|---|---|
| Crear partida | `Icons.add_circle_outline` | Etiqueta explícita en botón |
| Unirse a partida | `Icons.qr_code_scanner` | Etiqueta explícita en botón |
| Compartir invitación | `Icons.share_outlined` | `"Compartir invitación de partida"` |
| Copiar código | `Icons.content_copy` | `"Copiar código de partida"` |
| Jugador listo (lobby / ronda) | `Icons.check_circle` | `"Puntuación enviada"` / `"Jugador unido"` |
| Jugador pendiente | `Icons.schedule` | `"Pendiente de puntuar"` |
| Líder de la clasificación | `Icons.emoji_events_outlined` | `"Primer puesto"` |
| Insignia de cierre de ronda | `Icons.flag_outlined` / `Icons.stars` | `"Cerró la ronda"` / `"Cerró sin cartas"` |
| Corregir puntuación | `Icons.edit_outlined` | `"Corregir puntuación de la última ronda"` |
| Apuntar por otro jugador (anfitrión) | `Icons.person_add_alt` | `"Apuntar por {playerName}"` |
| Eliminar jugador (anfitrión) | `Icons.person_remove_outlined` | `"Eliminar a {playerName} de la partida"` |
| Puntuación editada (historial) | `Icons.history_edu` / `Icons.edit_note` | `"Ver historial de correcciones"` |
| Capturar con cámara | `Icons.camera_alt` | `"Capturar cartas"` |
| Entrada manual | `Icons.keyboard_outlined` | `"Introducir cartas manualmente"` |
| Restaurar valores por defecto | `Icons.restart_alt` | `"Restaurar valores por defecto"` |

---

# 4. Componentes transversales y estados de interfaz

## 4.1 Jerarquía de acciones en pantalla

Cada pantalla respeta una jerarquía clara de máximo tres niveles:

1. **Acción primaria (1 por pantalla):** `FilledButton` de ancho completo y altura mínima `52 dp` (`AppRadius.lg`), fijado en la zona inferior segura (`SafeArea`) cuando representa el avance del flujo (*Crear partida*, *Confirmar*, *Puntuar*, *Empezar*).
2. **Acción secundaria:** `OutlinedButton` o `FilledButton.tonal` (`48 dp` de altura mínima) para alternativas directas (*Unirse a partida*, *Introducir a mano*, *Cancelar arranque*).
3. **Acción terciaria / discreta:** `IconButton` o `TextButton` con área táctil mínima de `48 × 48 dp` (*Corregir última ronda*, *Restaurar valores*, *Salir*).

## 4.2 Estados globales (`AsyncValueView<T>`)

Toda pantalla conectada a streams o peticiones de Firestore implementa estados uniformes mediante el widget compartido `AsyncValueView`:

- **Cargando (`loading`):** `CircularProgressIndicator` centrado con texto descriptivo breve (*"Cargando partida..."*). En listas ya cargadas, las actualizaciones en tiempo real no muestran pantalla de carga completa; actualizan los valores en sitio.
- **Error (`error`):** Icono de alerta, mensaje humano traducido desde `Failure` y botón `OutlinedButton` de *Reintentar* o *Volver al inicio*.
- **Vacío (`empty`):** Mensaje guía claro cuando no hay elementos (ej. sin cartas añadidas todavía en entrada manual).

## 4.3 Reglas de diseño responsivo y accesibilidad

- **Pantallas compactas (ancho `360 dp`):** Uso obligatorio de `Expanded`, `Flexible` y `SingleChildScrollView` en formularios para evitar errores de *overflow*.
- **Escalado de texto del sistema:** Las filas del marcador (`StandingTile`) permiten envolver el nombre del jugador en 2 líneas (`maxLines: 2, overflow: TextOverflow.ellipsis`) manteniendo la puntuación alineada a la derecha.
- **Zonas táctiles:** Todos los controles interactivos (incluidos los botones `+` / `−` de ajuste de cartas y los iconos de historial) garantizan al menos `48 × 48 dp`.
- **Feedback háptico (`HapticFeedback`):**
  - `mediumImpact()` al detectar captura automática estable en el escáner.
  - `heavyImpact()` / vibración en el móvil del anfitrión cuando el lobby alcanza el cupo completo.
  - `lightImpact()` al incrementar o reducir el contador de cartas.

---

# 5. Diagrama de navegación y maquetas de pantallas

> Todas las funcionalidades de las maquetas están confirmadas en DF v0.2, incluidas el **arranque automático** (5.5), el **aviso discreto** de correcciones (5.6), la **corrección desde el resumen final** y la **unión con un toque a la revancha** (5.9).

## 5.1 Mapa general de flujos y rutas

```
[ / ] Inicio
  ├──▶ [ /create ] Crear partida (2 pantallas) ──────────┐
  │                                                      ▼
  └──▶ [ /join ] Unirse (QR / Código)            [ /game/:id/lobby ] Lobby
         ├── (partida iniciada) ──▶ Reconexión ──────────┤ (anfitrión inicia
         ▼                                               │  o cuenta atrás 3s)
       [ /join/:id/invite ] Invitación                   ▼
         ▼                                       [ /game/:id ] Pantalla de juego
       [ /join/:id/name ] Nombre ────────────────────────┤   ├──▶ [ .../score ] Escáner
                                                         │   │      ▼
                                                         │   │    [ .../score/confirm ] Confirmar
                                                         │   └──▶ [ .../correct ] Corrección
                                                         ▼ (última ronda completada)
                                                 [ /game/:id/results ] Resumen final
                                                   ├──▶ (Corrección última ronda)
                                                   └──▶ (Repetir partida ──▶ Nuevo Lobby)
```

---

## 5.2 Inicio (`/`)

Pantalla limpia centrada en las dos únicas acciones de entrada. Si `RestoreSessionUseCase` detecta una partida activa al arrancar, redirige automáticamente antes de mostrar esta vista.

> **Palos de la cabecera (decidido):** los iconos `♠ ♥ ♦ ♣` (sección 3.3) se añaden en la fase 7, Publicación (DT 15), junto con los iconos de la app. Hasta entonces la pantalla se muestra sin ellos.

```
+---------------------------------------+
|                                       |
|           [ ♠  ♥  ♦  ♣ ]              |
|                                       |
|           Continental Score           |
|     Puntuación rápida por ronda       |
|                                       |
|                                       |
|  +---------------------------------+  |
|  |  (+)  Crear partida             |  |  <- FilledButton (primary)
|  +---------------------------------+  |
|                                       |
|  +---------------------------------+  |
|  |  [QR] Unirse a partida          |  |  <- OutlinedButton
|  +---------------------------------+  |
|                                       |
+---------------------------------------+
```

---

## 5.3 Crear partida (`/create`)

Flujo de **2 pantallas** con indicador superior (`Stepper` lineal), según DF 5.2.

### Pantalla 1 de 2: Valores de las cartas

```
+---------------------------------------+
| <- Crear partida            Paso 1/2  |
| [=================|-----------------] |
+---------------------------------------+
| Valores de las cartas    [Restaurar]  |
| +-----------------------------------+ |
| | Comodín (JOKER)          [ 50  ]  | |
| | As (A)                   [ 20  ]  | |
| | Rey (K)                  [ 10  ]  | |  <- Un CardValueField por clase:
| | Reina (Q)                [ 10  ]  | |     las 14 son editables por
| | Jota (J)                 [ 10  ]  | |     separado (DF 4.1)
| | Diez (10)                [ 10  ]  | |
| +-----------------------------------+ |
| | v Otras cartas (2 al 9)           | |  <- Grupo plegable (ExpansionTile)
| +-----------------------------------+ |
|                                       |
| +-----------------------------------+ |
| |            Continuar              | |  <- FilledButton
| +-----------------------------------+ |
+---------------------------------------+
```

### Pantalla 2 de 2: Partida (jugadores, rondas y bono)

```
+---------------------------------------+
| <- Crear partida            Paso 2/2  |
| [===================================] |
+---------------------------------------+
| Tu nombre (Anfitrión)                 |
| +-----------------------------------+ |
| | Carlos                            | |  <- TextField
| +-----------------------------------+ |
|                                       |
| Número de jugadores                   |
| |        ( - )    4    ( + )        | |  <- PlayerCountSelector (2 a 8)
|                                       |
| Número de rondas                      |
| |        ( - )    7    ( + )        | |  <- RoundCountSelector (7 por defecto)
| | v Ver contratos de las rondas     | |  <- Plegable: siempre las primeras N
|                                       |     de la lista por defecto (DF 4.4)
|                                       |
| Bono por cerrar sin cartas            |
| +-----------------------------------+ |
| | ( ) Sin bono (0 pts)              | |
| | (*) Fijo (-10 pts)                | |  <- SegmentedButton (3 opciones)
| | ( ) Incremental (-10 x ronda)     | |
| +-----------------------------------+ |
|                                       |
| +-----------------------------------+ |
| |     Crear partida y generar QR    | |  <- FilledButton
| +-----------------------------------+ |
+---------------------------------------+
```

---

## 5.4 Unirse a partida (`/join`, `/join/:gameId/invite`, `/join/:gameId/name`, `/join/:gameId/reclaim`)

### Pantalla `/join` (Escáner QR o código manual)

```
+---------------------------------------+
| <- Unirse a partida                   |
+---------------------------------------+
|                                       |
|     +---------------------------+     |
|     |                           |     |
|     |      Visor cámara QR      |     |  <- QrScannerView (cuadrado 1:1)
|     |       [   +   +   ]       |     |
|     |                           |     |
|     +---------------------------+     |
|        Apunta al QR del anfitrión     |
|                                       |
| ---------- o introduce código ------- |
|                                       |
|   +-------------------------------+   |
|   |  A  B  C  2  3  4             |   |  <- 6 caracteres, mayúsculas,
|   +-------------------------------+   |     sin 0/O/1/I (tabular)
|   +-------------------------------+   |
|   |            Buscar             |   |
|   +-------------------------------+   |
+---------------------------------------+
```

### Pantallas `/invite`, `/name` y `/reclaim` (reconexión)

```
Invitación (/invite):                   Nombre (/name):
+-----------------------------------+   +-----------------------------------+
|                                   |   | <- Volver                         |
|      [Icono partida / naipes]     |   +-----------------------------------+
|                                   |   | ¿Cómo te llamas?                  |
|  "Carlos te ha invitado a         |   | +-------------------------------+ |
|   unirte a su partida"            |   | | Laura                         | |
|                                   |   | +-------------------------------+ |
|  4 jugadores · Bono fijo (-10)    |   | (Error inline si nombre repetido) |
|                                   |   |                                   |
|  +-----------------------------+  |   | +-------------------------------+ |
|  |       Aceptar invitación    |  |   | |        Entrar al lobby        | |
|  +-----------------------------+  |   | +-------------------------------+ |
|  |          Cancelar           |  |   +-----------------------------------+
|  +-----------------------------+  |
+-----------------------------------+

Reconexión (/reclaim), solo si la partida ya está iniciada:
+-----------------------------------+
| <- Volver                         |
+-----------------------------------+
| La partida ya ha empezado.        |
| ¿Quién eres?                      |
|                                   |
| [ 1. Carlos (Anfitrión)      > ]  |  <- Lista de jugadores existentes
| [ 2. Laura                   > ]  |     (ListTile, toque = recuperar
| [ 3. Miguel                  > ]  |      posición y entrar al juego)
+-----------------------------------+
```

**Estados de error contemplados en `/join`:** Tarjeta `JoinErrorView` con mensaje específico para *Partida no encontrada o caducada*, *Partida completa* o *Sin conexión*. Una partida *ya iniciada* no es un error: lleva a `/reclaim` y de ahí directamente a la pantalla de juego (DF 5.3 y 5.10).

---

## 5.5 Lobby / Sala de espera (`/game/:gameId/lobby`)

Mantiene la pantalla encendida (`wakelock_plus`). Incorpora el ajuste de jugadores esperados por el anfitrión y el arranque automático con cuenta atrás cancelable de `3 s` al completarse el cupo.

```
+---------------------------------------+
| Sala de espera            Código:     |
|                           ABC234 [cp] |
+---------------------------------------+
| +-----------------------------------+ |
| |        [  CÓDIGO QR  ]            | |  <- InviteCard (colapsable si hay
| |  [ Compartir por WhatsApp ]       | |     muchos jugadores)
| +-----------------------------------+ |
|                                       |
| Jugadores unidos: 3 / 4   [-] [+]     |  <- [-] [+] visible solo al anfitrión
| +-----------------------------------+ |     (mínimo = ya unidos)
| | (v) 1. Carlos (Anfitrión)         | |  <- primaryContainer suave
| | (v) 2. Laura                      | |
| | (v) 3. Miguel                     | |
| | (o) 4. Esperando jugador...       | |  <- CircularProgressIndicator mini
| +-----------------------------------+ |
|                                       |
| == Al completarse (ej. 4 / 4): =====  |
| +-----------------------------------+ |
| | ¡Todos listos! Empezando en 3s... | |  <- Banner con vibración + botón
| |                     [ Cancelar ]  | |     [Empezar ahora] / [Cancelar]
| +-----------------------------------+ |
+---------------------------------------+
```

---

## 5.6 Pantalla de juego (`/game/:gameId`)

Eje central de la aplicación. Muestra siempre los primeros puestos y al propio jugador aunque esté más abajo en la tabla (por ejemplo: `1, 2, 3 ... 6 (Tú)`), permitiendo abrir la hoja inferior con la lista completa.

```
+---------------------------------------+
| Ronda 2 de 7                   [Editar]| <- CorrectionIconButton (48x48dp)
| Un trío y una escalera                |    (abre corrección de la última ronda)
+---------------------------------------+
| Clasificación        [Ver todos (6)]  |  <- Abre FullStandingsSheet
| +-----------------------------------+ |
| | 1  [Trofeo] Laura  (v)    12 pts  | |  <- Fila desplegable (ExpansionTile)
| +-----------------------------------+ |
| | 2  Miguel          (v)    25 pts  | |  <- (v) = ya apuntó esta ronda
| +-----------------------------------+ |
| | 3  Ana             ( )    38 pts  | |  <- ( ) = pendiente de apuntar
| | --------------------------------- | |
| |   R1: 30  ·  R2: 8 [lápiz]        | |  <- Desglose desplegado al tocar
| |   [Corregir] [Apuntar por Ana]    | |  <- HostPlayerActions: solo lo ve
| |   [Eliminar de la partida]        | |     el anfitrión (DF 5.7 y 5.11)
| +-----------------------------------+ |
| | ...                               | |
| +-----------------------------------+ |
| | 6  Carlos (Tú)     ( )    64 pts  | |  <- Resaltada (primaryContainer)
| +-----------------------------------+ |
| | -  Pedro (Retirado)       71 pts  | |  <- Jugador eliminado: al final,
| +-----------------------------------+ |     atenuado, sin posición
|                                       |
|  (SnackBar discreto: "Miguel corrigió |
|   su puntuación de la Ronda 1")       |
|                                       |
| +-----------------------------------+ |
| |        [Cam]  Puntuar             | |  <- FilledButton (si aún no apuntó)
| +-----------------------------------+ |
|   (Si ya apuntó: tarjeta de espera    |
|    "Esperando a Ana y Carlos...")     |
+---------------------------------------+
```

**Hojas inferiores (`BottomSheet`) asociadas a esta pantalla:**
1. **`FullStandingsSheet`:** `DraggableScrollableSheet` con el listado completo de jugadores y sus desgloses desplegables.
2. **`ScoreEditsSheet`:** Se abre al pulsar el icono de lápiz junto a una puntuación editada; muestra el registro inmutable (`"Ronda 2: 25 -> 18 pts · 21:43"`).

---

## 5.7 Puntuar: Escáner (`/game/:gameId/score`) y Confirmación (`/score/confirm`)

### Paso A: Visor de cámara / Selector de cierre (`/score`)

Al entrar se abre la cámara directamente y la opción manual está siempre visible debajo: la pantalla ofrece **las dos opciones a la vez**. Cuando la detección se mantiene estable (> 1 s), la app **captura sola y carga la puntuación automáticamente** en la pantalla de confirmación, sin pulsar nada. Si el anfitrión está apuntando por otro jugador, la cabecera lo indica (`Puntuar por Ana · Ronda 2`). Si el jugador selecciona **Ha cerrado** o **Ha cerrado sin cartas**, se omite el escaneo y se guarda directamente con `0` puntos de cartas (aplicando el bono si procede).

```
+---------------------------------------+
| X  Puntuar · Ronda 2                  |
+---------------------------------------+
| Resultado de la ronda:                |
| [ No cerró ] [ Cerró ] [ Sin cartas ] |  <- SegmentedButton (3 opciones)
+---------------------------------------+
|                                       |
|   +-------------------------------+   |
|   |  +-------------------------+  |   |
|   |  |  [K]   [10]   [5]       |  |   |  <- DetectionOverlay:
|   |  |                         |  |   |     borde blanco (buscando) ->
|   |  |   Marco guía amplio     |  |   |     borde verde (estable > 1s)
|   |  +-------------------------+  |   |
|   |                               |   |
|   |   [  7 cartas · 38 pts  ]     |   |  <- LiveHandCounter (píldora)
|   +-------------------------------+   |
|                                       |
| +-----------------------------------+ |
| |         Capturar cartas           | |  <- FilledButton (también dispara
| +-----------------------------------+ |     auto al mantenerse estable)
| +-----------------------------------+ |
| |  Introducir puntuación a mano     | |  <- OutlinedButton (fallback
| +-----------------------------------+ |     inmediato si falla cámara)
+---------------------------------------+
```

### Paso B: Pantalla única de confirmación y ajuste (`/score/confirm`)

Compartida tanto si las cartas vienen del escáner como si se entró directamente en modo manual. Tras una captura automática llega con las cartas ya cargadas; el toque final en **Confirmar** se mantiene siempre en la v1 (DF 5.6).

```
+---------------------------------------+
| <- Revisar cartas · Ronda 2           |
+---------------------------------------+
| [!] Aviso: Laura ya marcó cierre en   |  <- DoubleCloseWarning (si aplica,
|     esta ronda. Revisa si es correcto.|     no bloqueante)
+---------------------------------------+
| Cartas en mano (agrupadas por valor)  |
| +-----------------------------------+ |
| | Comodín (50)    [-]   0   [+]     | |  <- CardCountRow (táctil 48dp)
| | As (20)         [-]   1   [+]     | |
| | Rey / K (10)    [-]   2   [+]     | |
| | Cinco / 5 (5)   [-]   1   [+]     | |
| | ...                               | |
| +-----------------------------------+ |
|                                       |
| +-----------------------------------+ |
| | Total ronda: 45 pts (4 cartas)    | |  <- Resumen calculado en vivo
| +-----------------------------------+ |
| |       Confirmar puntuación        | |  <- FilledButton
| +-----------------------------------+ |
+---------------------------------------+
```

---

## 5.8 Corrección de la última ronda (`/game/:gameId/correct`)

Accesible desde el icono de edición en la pantalla de juego (ronda en curso si ya se envió, y ronda anterior; si hay dos, un selector permite elegir) y, para el anfitrión, desde las acciones de la fila de cualquier jugador. También desde el resumen final, para la última ronda, mientras el anfitrión no haya creado la revancha. Reutiliza `OutcomeSelector` y `CardCountEditor`.

```
+---------------------------------------+
| <- Corregir Ronda 1                   |
+---------------------------------------+
| Jugador: Carlos                       |
| Puntuación registrada: 25 pts         |
+---------------------------------------+
| Nuevo resultado de la ronda:          |
| [ No cerró ] [ Cerró ] [ Sin cartas ] |
+---------------------------------------+
|                                       |
|     [ CardCountEditor reutilizado ]   |
|                                       |
+---------------------------------------+
| Nuevo total: 18 pts (antes 25 pts)    |
| * Este cambio quedará registrado.     |
| +-----------------------------------+ |
| |       Guardar corrección          | |  <- WriteBatch: actualiza score +
| +-----------------------------------+ |     crea doc en subcolección edits
+---------------------------------------+
```

---

## 5.9 Resumen final y repetir partida (`/game/:gameId/results`)

Se muestra automáticamente al completar la última ronda (`status == GameStatus.finished`). Incluye el acceso a corregir la última ronda hasta que el anfitrión inicie la repetición y la unión con un toque a la nueva partida (`nextGameId`).

```
+---------------------------------------+
| Partida finalizada           [Editar] |  <- Permite corregir última ronda
+---------------------------------------+     mientras no se repita partida
| +-----------------------------------+ |
| |         [Trofeo Dorado]           | |  <- WinnerBanner (primaryContainer)
| |    ¡Gana Laura con 45 puntos!     | |     (o lista de empatados)
| +-----------------------------------+ |
|                                       |
| Clasificación final                   |
| +-----------------------------------+ |
| | 1  Laura                  45 pts  | |  <- StandingsList completa
| |    R1: 12 · R2: -10 · R3: 43      | |     con desgloses desplegables
| +-----------------------------------+ |
| | 2  Miguel                 58 pts  | |
| +-----------------------------------+ |
| | 3  Carlos (Tú)            64 pts  | |
| +-----------------------------------+ |
|                                       |
| === Vista Anfitrión: ===============  |
| +-----------------------------------+ |
| |  Repetir partida (mismos jug.)    | |  <- FilledButton (crea nextGameId)
| +-----------------------------------+ |
| |         Salir al inicio           | |  <- TextButton
| +-----------------------------------+ |
|                                       |
| === Vista Resto de jugadores: ======  |
| +-----------------------------------+ |
| | Carlos ha creado la revancha      | |  <- Banner cuando nextGameId != null
| | [ Unirse a la nueva partida ]     | |     (unión con un toque)
| +-----------------------------------+ |
+---------------------------------------+
```

---

# 6. Catálogo base de textos (`app_es.arb`)

Todos los literales de la interfaz se centralizan en `lib/l10n/app_es.arb`. Las claves llevan el prefijo de su pantalla; los textos compartidos que no son de ninguna pantalla (estados de carga y error de `AsyncValueView`, mensajes genéricos de `Failure`) usan el prefijo `common` (`commonRetry`, `commonErrorUnknown`). A continuación se recogen las claves principales definidas por las pantallas anteriores:

| Clave ARB | Texto en español (`es`) | Contexto / Pantalla |
|---|---|---|
| `appTitle` | `"Continental Score"` | Título de la app e inicio |
| `homeCreateGame` | `"Crear partida"` | Inicio |
| `homeJoinGame` | `"Unirse a partida"` | Inicio |
| `setupStepCounter` | `"Paso {current} de {total}"` | Flujo de creación |
| `setupCardValuesTitle` | `"Valores de las cartas"` | Creación - Paso 1 |
| `setupOtherCards` | `"Otras cartas (2 al 9)"` | Creación - Paso 1 |
| `setupRestoreDefaults` | `"Restaurar"` | Creación - Paso 1 |
| `setupPlayersTitle` | `"Número de jugadores"` | Creación - Paso 2 |
| `setupRoundsTitle` | `"Número de rondas"` | Creación - Paso 2 |
| `setupRoundsContracts` | `"Ver contratos de las rondas"` | Creación - Paso 2 |
| `setupBonusTitle` | `"Bono por cerrar sin cartas"` | Creación - Paso 2 |
| `bonusNone` | `"Sin bono (0 pts)"` | Selector de bono |
| `bonusFixed` | `"Fijo (-{points} pts)"` | Selector de bono |
| `bonusScaled` | `"Incremental (-{points} × ronda)"` | Selector de bono |
| `hostScoreForPlayer` | `"Apuntar por {playerName}"` | Acciones del anfitrión |
| `hostRemovePlayer` | `"Eliminar de la partida"` | Acciones del anfitrión |
| `hostRemovePlayerConfirm` | `"¿Eliminar a {playerName}? Dejará de contar para avanzar de ronda."` | Diálogo de confirmación |
| `playerRemovedLabel` | `"Retirado"` | Marcador |
| `joinInviteMessage` | `"{hostName} te ha invitado a unirte a su partida"` | Pantalla de invitación |
| `joinErrorNotFound` | `"No hemos encontrado esa partida o ya ha caducado."` | Error al unirse |
| `joinErrorFull` | `"La partida ya está completa."` | Error al unirse |
| `joinErrorNameTaken` | `"Ese nombre ya está en uso en esta partida."` | Validación de nombre |
| `joinErrorOffline` | `"No hay conexión. Revisa tu red e inténtalo de nuevo."` | Error al unirse |
| `joinReclaimTitle` | `"La partida ya ha empezado. ¿Quién eres?"` | Reconexión |
| `lobbyPlayersCount` | `"Jugadores unidos: {joined} / {expected}"` | Sala de espera |
| `lobbyAutoStartBanner` | `"¡Todos listos! Empezando en {seconds}s..."` | Arranque automático |
| `gameRoundHeader` | `"Ronda {round} de {total}"` | Pantalla de juego |
| `gameScoreAction` | `"Puntuar"` | Pantalla de juego |
| `gameWaitingPlayers` | `"Esperando a que puntúen el resto de jugadores..."` | Tras enviar puntuación |
| `gamePeerEditedNotice` | `"{playerName} ha corregido su puntuación de la Ronda {round}"` | Aviso discreto |
| `outcomeNotClosed` | `"No cerró"` | Selector de resultado |
| `outcomeClosed` | `"Cerró"` | Selector de resultado |
| `outcomeClosedClean` | `"Sin cartas"` | Selector de resultado |
| `scannerLiveCounter` | `"{count, plural, =1{1 carta} other{{count} cartas}} · {points} pts"` | Contador cámara |
| `confirmDoubleCloseWarning` | `"Otro jugador ya marcó cierre en esta ronda. Revisa si es correcto."` | Confirmación |
| `resultsSingleWinner` | `"¡Gana {playerName} con {points} puntos!"` | Resumen final |
| `resultsTieWinners` | `"¡Empate en cabeza con {points} puntos!"` | Resumen final |
| `resultsRepeatGame` | `"Repetir partida"` | Resumen final (anfitrión) |
| `resultsJoinRematch` | `"Unirse a la nueva partida"` | Resumen final (invitados) |