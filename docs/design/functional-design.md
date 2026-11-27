---
title: "App de marcador para Continental"
subtitle: "Documento de diseño funcional (v0.2)"
date: "27 de noviembre de 2026"
lang: es
---

# 1. Resumen

Aplicación móvil sencilla, complemento del juego de mesa **Continental**. Cada jugador apunta su puntuación al final de cada ronda desde su propio móvil, ya sea **escaneando sus cartas con la cámara** o **introduciéndolas a mano**. La app mantiene un marcador global compartido en tiempo real, avanza de ronda cuando todos han apuntado y, al terminar la última ronda, muestra el resultado final con la opción de repetir partida.

**Estado del documento:** diseño de funcionalidad, flujos y arquitectura. Forma una serie con otros dos documentos, que se mantienen sincronizados:

- **DT:** diseño técnico Flutter (`technical-design.md`, v1.2). Las referencias "(DT 8.4)" apuntan a sus secciones.
- **DV:** diseño visual y de pantallas (`visual-design.md`, v1.1): estilos, maquetas y textos.

Si hay conflicto, este documento manda en el *qué* (reglas y flujos), el DT en el *cómo* técnico y el DV en el aspecto visual.

**Versión 0.2:** incorpora los cambios introducidos por el DT (avance de ronda, seguridad, empates, licencia del modelo) y cierra las propuestas y puntos abiertos de la v0.1 (sección 12).

**Convenciones del documento**

- **Decisión:** punto acordado durante el diseño.
- **Propuesta:** idea planteada y pendiente de confirmar (se agrupan en la sección 12).
- En Continental los puntos son penalización: **gana quien tiene menos puntos**.

# 2. Alcance de la v1

## 2.1 Incluido

- Crear partida y unirse mediante **QR, código corto o invitación por WhatsApp**.
- Sin login ni cuentas.
- Configuración de reglas al crear la partida, en dos pantallas: valores de las cartas; y número de jugadores, número de rondas y tipo de bono de cierre.
- Sala de espera (lobby) con contador de jugadores; el anfitrión puede subir o bajar el número de jugadores esperados.
- Marcador global compartido en tiempo real, con desglose por rondas.
- Puntuar por **escaneo con cámara** (modelo público como punto de partida) o **entrada manual**.
- Corrección de la última puntuación enviada por cada jugador; el anfitrión puede corregir la de cualquiera. Todo queda en un registro de cambios.
- Gestión de jugadores ausentes por el anfitrión: eliminarlo de la partida o apuntar por él.
- Resumen final con ganador y **repetir partida** con los mismos jugadores.
- Reconexión de jugadores a una partida en curso.

## 2.2 Fuera de alcance (de momento)

- Perfiles de usuario, login, historial persistente de partidas y guardado de resultados en cuenta.
- Finalización anticipada de la partida (termina al acabar la última ronda).
- Varios idiomas: la app es **solo en español** (con los textos en ARB para poder añadir idiomas más adelante).
- Enlaces profundos (deep links) desde la invitación (sección 12).

# 3. Stack tecnológico

| Área | Decisión |
|---|---|
| Aplicación | **Flutter**, para Android e iOS desde una única base de código |
| Distribución | Publicación en Google Play y App Store |
| Backend | **Firebase**, sencillo: Cloud Firestore y autenticación anónima |
| Visión | Detector de cartas **en el propio móvil** (TFLite en Android/iOS) |
| Entorno de desarrollo | VS Code con las extensiones Flutter y Dart, más el Android SDK |
| iOS | Requiere un Mac con Xcode (o compilación en la nube) y cuenta de Apple Developer |
| Enlace con Firebase | Firebase CLI y FlutterFire CLI (`flutterfire configure`) para Android e iOS |
| Repositorio | GitHub, público bajo AGPL-3.0: https://github.com/Iniclive/Continental-Score |

## 3.1 Firebase y cuotas

- **Cloud Storage** ya no está incluido en el plan gratuito (Spark). La app no sube archivos, por lo que no se necesita.
- **Firestore** mantiene cuota gratuita en Spark: del orden de 50 000 lecturas y 20 000 escrituras al día y 1 GiB de datos (cifras consultadas en noviembre de 2026; verificar en la página de precios de Firebase antes de publicar).
- **Realtime Database** también tiene cuota gratuita, pero limita a 100 conexiones simultáneas por proyecto en Spark, por lo que se prefiere **Firestore**.
- Una partida de 4 jugadores y unas 8 rondas consume muy pocas operaciones. Lo que más consume son los *listeners* en tiempo real.
- Si fuese necesario pasar al plan Blaze, conserva la cuota gratuita de Spark; conviene configurar alertas de presupuesto.

# 4. Reglas de juego configurables

Se configuran al crear la partida y quedan **bloqueadas cuando la partida se inicia**.

## 4.1 Valores de las cartas

Un valor configurable al crear la partida por cada una de las **14 clases** de carta: 2, 3, 4, 5, 6, 7, 8, 9, 10, J, Q, K, As y comodín. Se muestran con los valores por defecto ya precargados (del 2 al 10, su número; J, Q y K, 10; As, 20; comodín, 50), ordenados por relevancia (comodín, As, figuras y 10 primero; el resto de cartas plegado en "Otras cartas") y con un botón para restaurar los valores por defecto.

El palo de la carta no influye en la puntuación.

## 4.2 Bono por cerrar sin cartas

Regla controvertida, por lo que se elige al crear la partida (segunda pantalla de configuración) entre tres tipos:

| Modo | Efecto |
|---|---|
| Sin bono | No hay puntuación negativa |
| Fijo (por defecto) | -10 puntos |
| Incremental | -10 por el número de la ronda (-10, -20, -30...) |

La cantidad base (10) no es editable en la v1, aunque el modelo de datos la guarda (`step`) para poder hacerlo más adelante.

## 4.3 Resultado del jugador en una ronda

Se distinguen tres casos al introducir la puntuación:

| Resultado | Significado | Puntos de cartas | Bono |
|---|---|---|---|
| No ha cerrado | El jugador no ha terminado la ronda | Los de sus cartas | No |
| Ha cerrado la ronda | Termina la ronda tras poner sus cartas en la mesa | 0 | No |
| Ha cerrado sin cartas en la jugada | Se queda sin cartas al hacer la jugada | 0 | **Sí**, según la regla configurada |

Si dos jugadores marcan cierre en la misma ronda, la app lo avisa para que se revise, pero no lo bloquea. Tampoco se obliga a que haya un cierre en cada ronda.

## 4.4 Rondas

Lista de rondas con su objetivo (contrato). El **número de rondas** se elige en la segunda pantalla de configuración. Por defecto son **7**:

| Ronda | Contrato |
|---|---|
| 1 | Dos tríos |
| 2 | Un trío y una escalera |
| 3 | Dos escaleras |
| 4 | Tres tríos |
| 5 | Dos tríos y una escalera |
| 6 | Un trío y dos escaleras |
| 7 | Tres escaleras |

Sea cual sea el número de rondas elegido, **siempre se empieza por la ronda 1 y se sube desde ahí**: con N rondas se juegan las **primeras N** de esta lista. (Orden confirmado en la v0.2.)

# 5. Flujos y pantallas

## 5.1 Inicio

Dos opciones principales: **Crear partida** y **Unirse a partida**.

## 5.2 Crear partida (2 pantallas de configuración)

1. **Valores de las cartas:** confirmar el listado de valores precargado y modificar los que se quiera (sección 4.1).
2. **Partida:** nombre del anfitrión, **número de jugadores** (de 2 a 8), **número de rondas** (por defecto 7, sección 4.4) y **tipo de bono de cierre**: sin bono, fijo (-10) o incremental (-10 x ronda) (sección 4.2). Al confirmar se genera la partida con su **QR** y se pasa al lobby.

Para invitar a otros jugadores se ofrece, además del QR, un **código corto** (6 caracteres, sin caracteres confusos como 0/O o 1/I) y el **envío por WhatsApp** mediante el menú de compartir del sistema, con el código y el enlace a la tienda de aplicaciones.

Quien crea la partida es el **anfitrión (host)**.

## 5.3 Unirse a partida

1. Escaneo del QR (o introducción del código).
2. **Pantalla de invitación:** "[Anfitrión] te ha invitado a unirte a su partida", con botón de **aceptar**.
3. **Pantalla de nombre:** introducir el nombre de usuario (se comprueba que no esté repetido) y pasar al lobby.

Estados de error contemplados: partida no encontrada o caducada, partida completa, sin conexión y partida ya iniciada. En este último caso no es un error: tras la pantalla de invitación se muestra la **pantalla de reconexión** (sección 5.10), que lleva directamente a la pantalla de juego.

## 5.4 Lobby (sala de espera)

- Muestra un hueco por jugador esperado: **"Jugador 2 ... icono de carga"**, que pasa a mostrar el nombre con un **check** al unirse.
- Contador de jugadores unidos, por ejemplo **2/4**.
- El anfitrión ocupa el primer hueco desde el principio.
- **Solo el anfitrión** puede subir o bajar el número de jugadores esperados, sin bajar de los ya unidos ni pasar de 8.
- Al completarse el número de jugadores, el móvil del anfitrión vibra y la partida **arranca sola tras una cuenta atrás de 3 s**, que se puede cancelar o adelantar ("Empezar ahora"). Requiere que el anfitrión tenga la app abierta en el lobby, por lo que la pantalla se mantiene encendida (`wakelock_plus`). El anfitrión también puede empezar a mano.

## 5.5 Pantalla de juego

De arriba abajo:

1. **Ronda y reglas:** por ejemplo "Ronda 2 de 7 · Trío y escalera", con el **icono pequeño de corrección** a la derecha de la cabecera (sección 5.7).
2. **Marcador** en vertical, ordenado de menor a mayor puntuación (quien va en cabeza tiene menos puntos). Los empatados comparten posición y se salta la siguiente (1, 2, 2, 4):
   - Muestra los **primeros puestos** y siempre al **propio jugador** con su posición (por ejemplo: 1, 2, 3, 4 ... 7).
   - Es ampliable o con *scroll* al seleccionar, para ver la lista completa (hoja inferior).
   - Incluye la puntuación de cada jugador, un indicador de quién ya ha apuntado en la ronda en curso y una insignia de quién cerró.
   - Cada fila es **desplegable** y muestra el desglose de puntos por rondas (sección 5.8).
3. **Acciones:** **Puntuar** (escaneo o entrada manual).

Cuando todos los jugadores han apuntado, la ronda avanza a la siguiente. Una vez enviada la puntuación propia, los botones se sustituyen por un mensaje de espera.

## 5.6 Puntuar (escáner y entrada manual)

- Al pulsar **Puntuar**, se abre la pantalla del escáner, que ofrece **las dos opciones a la vez**: la cámara (abierta automáticamente) y el botón **Introducir puntuación manualmente**. Si el escáner no está disponible (sin permiso de cámara, o modelo no cargado), se abre directamente la entrada manual.
- Selector del resultado de la ronda (sección 4.3). Si el jugador cerró, no se usa la cámara y se guarda con 0 puntos de cartas.
- **Si el escáner detecta las cartas de forma estable, captura solo y carga la puntuación automáticamente**, sin pulsar nada. El botón **Capturar** sigue disponible para forzar la captura.
- La puntuación cargada se muestra en la **pantalla de confirmación**, con las cartas detectadas agrupadas por valor. Con un toque se puede corregir un valor, añadir o quitar cartas. Un último toque en **Confirmar** guarda la puntuación. Este paso se mantiene al menos hasta que el escáner esté probado.

Detalles del escáner en la sección 6.

## 5.7 Corrección de la última ronda

- Acceso desde un **icono pequeño en la pantalla de juego**, que abre un submenú con los puntos de la última ronda para modificarlos y guardarlos.
- **Cada jugador puede corregir sus puntuaciones de la última ronda**: la de la ronda en curso si ya la envió y la ronda aún no ha avanzado, y la de la ronda anterior. Las rondas más antiguas no se pueden tocar. Si tiene ambas, el submenú le deja elegir cuál.
- **El anfitrión puede corregir la última puntuación de cualquier jugador**, con el mismo límite de rondas. Lo hace desde la fila del jugador en el marcador.
- Se **guarda un registro de cada modificación** (valor y resultado anteriores, valor y resultado nuevos, quién la hizo y hora), visible en el desglose de la puntuación total.
- Las puntuaciones corregidas se marcan con un icono de lápiz; al pulsarlo se ve el historial, por ejemplo "Ronda 3: 25 -> 18".
- Cuando otro jugador (o el anfitrión) corrige una puntuación, el resto ve un **aviso discreto** (por ejemplo, "Miguel ha corregido su puntuación de la Ronda 1").

## 5.8 Desglose de puntuación

Considerado **necesario** en el diseño. Se muestra de forma desplegable en cada fila del marcador, tanto en la pantalla de juego como en la lista completa y en el resumen final: puntos de cada ronda en formato compacto (por ejemplo, "R1 12 · R2 -10 · R3 25"), con la indicación de las puntuaciones editadas y acceso a su historial.

## 5.9 Resumen final y repetir partida

La partida termina al acabar la **última ronda**.

- **Arriba:** mensaje del ganador (en el lugar donde iría la ronda), por ejemplo "Gana [jugador] con 45 puntos". En caso de empate, se muestran todos los empatados.
- **Centro:** listado de puntuaciones, similar al de la pantalla de juego pero **completo**, con el desglose desplegable.
- **Abajo:** en lugar de las opciones de puntuar, la función de **repetir partida** para el anfitrión. El resto de jugadores ven un mensaje de espera y un botón de salir; cuando el anfitrión crea la revancha, les aparece **"Unirse a la nueva partida"** para entrar con un toque.
- Hasta que el anfitrión repita la partida, se puede **corregir la última ronda** desde esta pantalla, con las mismas reglas de 5.7.

Al repetir, se crea una partida nueva con los mismos jugadores y, por defecto, las mismas reglas.

## 5.10 Reconexión

- Si el jugador cierra o se le cuelga la app (sin reinstalarla), vuelve a entrar en su partida de forma automática, porque su identificador de dispositivo se conserva.
- Si cambia de móvil o reinstala, **vuelve a escanear el QR** y, al ser una partida ya iniciada, elige quién es de la lista de jugadores existentes y recupera su posición. Si la partida sigue en el lobby, basta con unirse de nuevo con el mismo nombre. Con esto se cubre la idea original de recuperar la posición al elegir el mismo nombre.
- Se asume que, si el anfitrión pierde el móvil, tiene mayores problemas que la partida; este caso **no se contempla**.

## 5.11 Jugador que abandona la partida

Si un jugador se va a mitad de partida, la ronda no podría avanzar. El anfitrión tiene dos opciones desde la fila del jugador en el marcador:

- **Apuntar por él:** abre la misma pantalla de puntuar (normalmente con entrada manual) y guarda la puntuación en nombre de ese jugador. Queda marcada como apuntada por el anfitrión.
- **Eliminarlo de la partida:** deja de contar para el avance de ronda y no puede volver a entrar. Sus puntos se conservan en el marcador con la etiqueta "Retirado", al final de la lista y sin optar a ganar.

Ambas acciones piden confirmación.

# 6. Visión por computador (escaneo de cartas)

## 6.1 Planteamiento

- El problema es de **detección de objetos en vídeo**, no de OCR clásico: un detector (tipo YOLO) que identifica cada carta y su valor.
- Solo importa el **valor** (unas 14 clases), no el palo.
- **Ruta de trabajo:** objetivo ideal, un **detector propio** entrenado con un dataset propio; como primer paso, probar un **modelo público** de cartas. **La v1 se publica con el escáner implementado** (interfaz, cámara, captura y confirmación) aunque el modelo no esté aún optimizado; mejorar el modelo no exige cambiar la app.
- Los modelos públicos suelen etiquetar valor y palo (por ejemplo "10H"); se mapea al valor en código.

## 6.2 Captura en directo

- La cámara muestra un **rectángulo guía amplio**. El modelo se ejecuta sobre los fotogramas en directo para comprobar si se detectan las cartas.
- Se dibujan las **cajas detectadas** sobre las cartas, un **contador en directo** (por ejemplo, "7 cartas · 38 pts") y el recuadro pasa a verde cuando la detección es estable. Es el equivalente al encuadre de un documento de identidad.
- Captura automática cuando la detección se mantiene estable durante algo más de un segundo, con botón manual siempre disponible.
- Para el feedback en directo se necesita **modelo en el móvil** (TFLite); un modelo en la nube no es válido para esta pantalla.
- Implementación orientativa en Flutter: plugin `camera` con flujo de imágenes, inferencia en un *isolate* y conversión de formato de imagen según plataforma. Rendimiento realista con un modelo ligero: 5-15 fotogramas por segundo en gama media.

## 6.3 Riesgos conocidos

1. **Cartas contadas dos veces:** cada carta tiene el índice en dos esquinas, y en abanico el detector podría duplicarla. No se puede deduplicar por valor, porque con dos barajas puede haber cartas iguales legítimas.
2. **Cartas solapadas:** solo se ve la esquina; se recomienda extender las cartas en fila.
3. **Iluminación, brillos y fondos**, y barajas con diseños distintos.
4. **Licencia (decidido):** Ultralytics YOLO usa AGPL-3.0. Se acepta: el proyecto es personal, gratuito y se publica completo en un repositorio público de GitHub bajo AGPL-3.0. Queda un riesgo residual en la App Store, aceptado; si hiciera falta, se sustituye el modelo por uno permisivo (YOLOX, MediaPipe) sin tocar la app (DT 18 y 19.10).

# 7. Arquitectura de datos (propuesta técnica)

Base de datos en Cloud Firestore. El identificador de la partida es el **código de invitación**.

```
games/{gameId}
  hostUid, hostName
  status: "lobby" | "playing" | "finished"
  currentRound
  totalRounds
  expectedPlayers               // 2..8; el anfitrión lo cambia en el lobby
  activeSlots: [1, 2, 4]        // huecos que cuentan para el avance de ronda
  createdAt, expiresAt          // para el TTL
  nextGameId                    // al repetir partida
  rules:
    cardValues: { "2":2, ..., "10":10, "J":10, "Q":10, "K":10,
                  "A":20, "JOKER":50 }
    goOutBonus: { mode: "none" | "fixed" | "scaled", step: 10 }
    rounds: [ { n:1, contract:"Dos tríos" }, ... ]   // totalRounds elementos

games/{gameId}/players/{slot}   // slot = 1..expectedPlayers
  name, uid, order, joinedAt
  status: "active" | "removed"   // "removed" = eliminado por el anfitrión

games/{gameId}/scores/{round}_{slot}
  round, slot
  cardPoints
  cards: { "K":2, "5":1 }       // detalle opcional (escaneo o entrada manual)
  outcome: "none" | "closed" | "closedClean"
  submittedAt
  submittedByUid                // distinto del jugador si apuntó el anfitrión
  edited: bool                  // para mostrar el lápiz sin leer el historial

games/{gameId}/scores/{id}/edits/{editId}   // registro inmutable
  previousCardPoints, previousOutcome
  newCardPoints, newOutcome
  editedByUid
  editedAt
```

**Cálculo de totales** (en cada móvil, a partir de las reglas):

- Bono de una ronda: solo si `outcome == "closedClean"`. Es `-step` en modo fijo o `-step x ronda` en modo incremental (`scaled`).
- Total del jugador = suma de `cardPoints` de todas las rondas + bonos.
- Una ronda está **completa** cuando existe la puntuación de esa ronda de cada hueco de `activeSlots` (los jugadores eliminados no cuentan). **El último jugador que envía su puntuación** avanza `currentRound` (o, tras la última ronda, pone la partida en `finished`) en la misma transacción de Firestore que guarda su puntuación. Así el avance no depende de que el móvil del anfitrión siga abierto (detalle en DT 8.4).
- Al finalizar, `currentRound` pasa a `totalRounds + 1`, de modo que la última ronda cuenta como "ronda anterior" a efectos de corrección.
- No se usan Cloud Functions (requerirían plan Blaze).

**Limpieza:** las partidas son temporales; se caducan con TTL de Firestore. `expiresAt` se fija a **24 horas** al crear la partida y se renueva a 24 horas en cada avance de ronda y al finalizar, para poder consultar el resultado. El TTL de Firestore no borra las subcolecciones por sí solo: se configura la política TTL también sobre `players` y `scores` (con su propio `expiresAt`).

**Hueco como identificador del jugador:** usar el número de hueco como ID del documento de jugador evita que dos personas ocupen el mismo hueco y limita el número de jugadores a `expectedPlayers` sin tener que contar documentos.

# 8. Seguridad (propuesta técnica)

Autenticación **anónima** de Firebase para identificar cada dispositivo sin login. Esbozo de reglas de Firestore (pendiente de validar con el emulador de Firebase):

- Lectura de la partida: usuarios autenticados que conozcan el ID. **No se permite listar partidas.**
- Creación de partida: el creador queda como `hostUid`.
- Iniciar la partida (`lobby -> playing`) y repetirla: solo el anfitrión. `rules` solo se puede modificar mientras `status == "lobby"`.
- Avanzar la ronda o finalizar la partida: **cualquier jugador de la partida**, solo cambiando `currentRound` (+1) o `status` (`playing -> finished`), y solo si existen las puntuaciones de todos los jugadores de esa ronda (comprobado sobre los IDs deterministas `{round}_{slot}`).
- Jugadores: cada uno crea su documento con su `uid`; puede borrarlo mientras la partida está en `lobby`; el anfitrión puede borrar el de cualquiera en el lobby y, con la partida iniciada, **marcarlo como eliminado** (`status = "removed"` y quitarlo de `activeSlots`).
- `expectedPlayers`: solo el anfitrión y solo en `lobby`, entre el número de unidos y 8.
- Puntuaciones: cada jugador crea la suya; **el anfitrión puede crear la de cualquier jugador activo** (apuntar por un ausente). Un jugador puede **modificar solo la propia** y el anfitrión **la de cualquiera**, en ambos casos solo de la ronda en curso o la anterior (`round >= currentRound - 1`), sin cambiar `slot` ni `round`. Cada modificación crea un documento en `edits`, que no se puede editar ni borrar.
- Reconexión: un jugador puede actualizar solo el campo `uid` de su documento de jugador.
- Además, validaciones de formato (tipos, rangos de puntos razonables) y, más adelante, **App Check** para que solo la app auténtica hable con Firebase.

**Límites asumidos:** un código corto es más fácil de adivinar que un identificador largo y cualquiera con el QR puede unirse o hacerse pasar por otro jugador en una partida iniciada. Es un riesgo aceptable para partidas entre amigos con datos sin valor.

# 9. Plan de desarrollo por fases

| Fase | Contenido |
|---|---|
| 0. Alcance | Cerrar el alcance de la v1 y las reglas configurables (este documento) |
| 1. App base | Marcador completo en Flutter con **entrada manual**, lobby, reconexión, desglose y corrección, sobre Firestore |
| 2. Viabilidad de visión | **Prototipo técnico:** proyecto Flutter mínimo con cámara y modelo público en directo; medir rendimiento, precisión con cartas solapadas y los riesgos de la sección 6.3. Se hace en paralelo con la fase 1 |
| 3. Dataset propio | 200-500 fotos de manos reales (luz, mesas y solapamientos variados, comodines incluidos), etiquetadas por valor (14 clases) y ampliadas con los fallos detectados |
| 4. Entrenamiento y exportación | Entrenar con **Ultralytics YOLO** en vast.ai o Google Colab desde un modelo preentrenado y exportar a LiteRT/TFLite (DT 19) |
| 5. Integración del escaneo | Cámara, inferencia en el móvil, recuadro guía, suma de puntos y pantalla de confirmación |
| 6. Pruebas reales | Partidas reales con distintos grupos, mesas y barajas; medir correcciones necesarias; varios móviles, incluida la gama baja |
| 7. Publicación | Cuenta de desarrollador en Google Play (con fase de pruebas cerradas, si procede) y Apple Developer Program; ficha, capturas, icono y política de privacidad; revisar que no se usen imágenes de barajas con copyright |

**Prioridad:** fases 1 y 2 en paralelo al principio. Si la visión no resulta, aún se dispone de una app de marcador útil con entrada manual.

# 10. Reglas técnicas útiles para la implementación

- El **modelo de detección debe ser intercambiable** detrás de una interfaz sencilla (imagen de entrada, lista de cartas de salida), para sustituir el modelo público por el propio sin tocar el resto.
- La pantalla de confirmación y corrección es la misma sea cual sea el origen de las cartas (escaneo o entrada manual).
- El valor de las cartas y las reglas viajan con la partida, no con el dispositivo.
- Datos de la partida en curso únicamente; ninguna persistencia de usuario en la v1.

# 11. Decisiones tomadas (resumen)

| Tema | Decisión |
|---|---|
| Plataforma | Flutter, Android e iOS, con publicación en tiendas |
| Cuentas | Sin login ni autenticación de usuario |
| Backend | Sencillo, con Firebase (Firestore) |
| Cada jugador apunta | Desde su propio móvil |
| Visión | Modelo público al principio, detector propio como objetivo |
| Valores de cartas | Configurables al crear la partida |
| Bono de cierre | A elegir: sin bono, fijo (-10) o incremental (-10 x ronda); solo aplica a "cerrar sin cartas en la jugada" |
| Creación de partida | 2 pantallas: valores de cartas; y nombre, jugadores, rondas y bono |
| Rondas | Número configurable (7 por defecto); siempre se juegan las primeras N de la lista |
| Escáner en la v1 | Incluido e implementado, aunque el modelo no esté optimizado; siempre con confirmación |
| Invitación | QR, código y envío por WhatsApp |
| Número de jugadores | De 2 a 8; se indica al crear la partida y solo el anfitrión lo cambia en el lobby |
| Unirse | Pantalla de invitación + pantalla de nombre + lobby |
| Pantalla de juego | Ronda y reglas, marcador de cabeza con el propio jugador siempre visible, acciones debajo |
| Desglose | Necesario; desplegable en las listas |
| Corrección | Ronda en curso (si ya se envió) y anterior; cada jugador la suya y el anfitrión la de cualquiera; con registro visible en el desglose |
| Jugador ausente | El anfitrión puede apuntar por él o eliminarlo de la partida |
| Puntuar | Escáner y entrada manual en la misma pantalla; el escáner carga la puntuación automáticamente al detectar las cartas |
| Fin de partida | Al acabar la última ronda; sin finalización anticipada |
| Resumen final | Mensaje del ganador, lista completa y repetir partida para el anfitrión |
| Reconexión | Volver a leer el QR y recuperar la posición |
| Máximo de jugadores | 8 (a validar con el emulador, DT 16.2) |
| Anfitrión que pierde el móvil | No se contempla |
| Estilos | Material 3, definidos en el DV |
| Avance de ronda | Lo hace el último jugador en apuntar, en la misma transacción |
| Empates | Posición compartida y se salta la siguiente (1, 2, 2, 4); ganan todos los que están en 1.ª posición |
| Licencia | Repositorio público en GitHub bajo AGPL-3.0; detector entrenado con Ultralytics YOLO |
| Idioma | Solo español |

# 12. Decisiones cerradas en la v0.2 y puntos abiertos

**Cerradas en la v0.2**

- Edición por el anfitrión: **sí**, puede corregir la última ronda de cualquier jugador (5.7).
- Modificar el número de jugadores esperados desde el lobby: **sí, solo el anfitrión** (5.4).
- Rondas: el número se elige al crear la partida y **siempre se juegan las primeras N** de la lista por defecto, que empieza por "dos tríos" (4.4).
- Jugador eliminado: sus puntos se conservan como **"Retirado"**, al final de la lista y sin optar a ganar (5.11).
- Captura automática del escáner: **se mantiene la pantalla de confirmación** con el toque final en **Confirmar**. Se podrá replantear cuando el escáner esté probado (5.6).
- Bono de cierre: **tres tipos**, sin bono, fijo e incremental (4.2).
- Corrección de la última ronda desde el resumen final, hasta que el anfitrión repita la partida: **sí** (5.9).
- Arranque automático con cuenta atrás de 3 s cancelable al completarse el lobby: **sí** (5.4).
- Unirse a la partida repetida con un toque: **sí** (5.9).
- Aviso discreto cuando otro jugador (o el anfitrión) corrige una puntuación: **sí** (5.7).
- Valores de las cartas: los de 4.1 son los **valores por defecto precargados**, modificables al crear la partida.
- Escáner en la v1: **la v1 se publica con el escáner implementado** detrás de la interfaz `CardDetector`, aunque el modelo aún no esté optimizado; la entrada manual está siempre disponible en la misma pantalla (6.1).
- Tratamiento de empates: posición compartida (1, 2, 2, 4) y ganan todos los de la 1.ª posición.
- Licencia del modelo: AGPL-3.0 con Ultralytics YOLO (6.3).
- Enlace profundo (deep link) desde WhatsApp: **para una fase posterior**, porque exige dominio propio y *App Links / Universal Links*. Firebase Dynamic Links se discontinuó en 2025.

**Puntos abiertos**

- Nombre de la aplicación: provisional **"Continental Score"**, igual que el repositorio de GitHub.

# 13. Diseño visual

Los estilos (Material 3 con verde tapete y rojo carmesí), la tipografía, los tokens, las maquetas de cada pantalla y el catálogo de textos están en el **DV**.
