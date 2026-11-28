---
description: Índice de datos y seguridad en Firestore (DF 7-8, DT 8, DF 3.1). Léelo para Firestore, DTO, repositorios o reglas de seguridad.
---

# Firestore: índice operativo

## Modelo y seguridad (DF 7, DF 8)

- **Documentos y campos:** `games/{gameId}` (el ID es el código de invitación; `status`, `currentRound`, `totalRounds`, `expectedPlayers`, `activeSlots`, `expiresAt`, `nextGameId`, `rules`), `players/{slot}`, `scores/{round}_{slot}` y `edits/{editId}` inmutable. Totales calculados en cada móvil.
  → [DF 7](../../docs/design/functional-design.md#7-arquitectura-de-datos-propuesta-técnica) · título: "7. Arquitectura de datos (propuesta técnica)"
- **Permisos:** autenticación anónima; leer sin listar; anfitrión inicia, repite y cambia `expectedPlayers` en `lobby`; cualquier jugador avanza la ronda si están todas las puntuaciones; puntuaciones propias (el anfitrión, las de cualquiera) solo de la ronda en curso o la anterior; reconexión cambia solo `uid`.
  → [DF 8](../../docs/design/functional-design.md#8-seguridad-propuesta-técnica) · título: "8. Seguridad (propuesta técnica)"
- **Proveedor anónimo:** activado desde `firebase.json` (`auth.providers.anonymous`) con `firebase deploy --only auth`; ese comando solo activa, nunca desactiva. El emulador de Auth no lo necesita. La app inicia sesión al arrancar sin bloquear (`sessionProvider`).
- **Cuotas del plan Spark:** del orden de 50 000 lecturas y 20 000 escrituras al día; lo que más consume son los listeners. Sin Cloud Functions ni Cloud Storage.
  → [DF 3.1](../../docs/design/functional-design.md#31-firebase-y-cuotas) · título: "3.1 Firebase y cuotas"

## Capa de datos (DT 8)

- **Colecciones:** `games/{gameId}`, `players/{slot}`, `scores/{round}_{slot}` y `scores/{id}/edits/{editId}`.
  → [DT 8.1](../../docs/design/technical-design.md#81-mapa-de-colecciones-df-7) · título: "8.1 Mapa de colecciones (DF 7)"
- **Repositorios:** interfaces `GameRepository`, `PlayerRepository` y `ScoreRepository` en `game/domain/repositories`; `submit` devuelve `SubmitResult`.
  → [DT 8.2](../../docs/design/technical-design.md#82-repositorios-interfaces-en-gamedomainrepositories) · título: "8.2 Repositorios (interfaces en `game/domain/repositories`)"
- **Las 10 reglas de la capa de datos:**
  1. DTO ≠ entidad: `freezed` + `json_serializable`, convertidores `Timestamp` ↔ `DateTime`, mapeadores a entidades puras.
  2. Los repositorios traducen `FirebaseException` → `Failure`; nada de Firebase llega a `presentation`.
  3. Un listener por colección y partida, compartido por providers `autoDispose`; nunca uno por jugador o widget.
  4. Unirse: elegir el primer hueco libre y crearlo con `set`; si hay carrera, reintentar con el siguiente.
  5. Corrección atómica: puntuación (`edited = true`) + documento de `edits` en un mismo `WriteBatch`.
  6. `FieldValue.serverTimestamp()` en `submittedAt`, `editedAt` y `joinedAt`.
  7. Avance de ronda en la misma transacción del último envío (DT 8.4).
  8. Código de invitación en el dominio (`InviteCodeGenerator`, sin 0/O/1/I); reintentar si colisiona.
  9. TTL: `expiresAt` = 24 h al crear, renovado en cada avance y al finalizar, también en `players` y `scores`.
  10. `firestore.rules` versionado y probado con el emulador.

  → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) · título: "8.3 Reglas de la capa de datos"
- **Transacción de envío:** leer la partida y las puntuaciones de los demás `activeSlots` por ID determinista → escribir la propia → si están todas y `currentRound` no cambió, `currentRound + 1` y renovar `expiresAt` (en la última ronda, `status = finished` con `currentRound = totalRounds + 1`). Atómica, sin doble avance y sin red → `NetworkFailure` + reintentar. Incluye la tabla de cambios de reglas respecto a DF 8.
  → [DT 8.4](../../docs/design/technical-design.md#84-avance-de-ronda-y-reglas-de-seguridad-afectadas) · título: "8.4 Avance de ronda y reglas de seguridad afectadas"
- **Tipos de `Failure`** para traducir errores.
  → [DT 9.4](../../docs/design/technical-design.md#94-errores-coreerror) · título: "9.4 Errores (`core/error`)"
- **Secretos:** `firebase_options.dart`, `google-services.json` y `GoogleService-Info.plist` no son secretos; claves de firma, cuentas de servicio y `.env`, sí.
  → [DT 13.7](../../docs/design/technical-design.md#137-calidad-y-proceso) · título: "13.7 Calidad y proceso"

## Pendiente: no decidir sin preguntar

- **Límite de accesos a documentos en las reglas con 8 jugadores:** validar en el emulador; si no cabe, usar el contador `submittedCount` → [DT 16.2](../../docs/design/technical-design.md#162-pendientes-que-se-resolverán-durante-el-desarrollo), punto 5.
- **Validaciones de formato:** DF 8 pide rangos de puntos "razonables", pero no fija límites.
- **Política TTL:** se configura fuera del repo (consola o `gcloud`); no está definido cómo ni quién lo hace.
- **App Check:** fase 7 ([DT 12.1](../../docs/design/technical-design.md#121-de-ejecución-dependencies)); no añadirlo antes.
