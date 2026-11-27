---
description: Protege el acceso a Firestore, las transacciones y las reglas de seguridad.
paths:
  - "lib/**/data/**"
  - "firestore.rules"
  - "firestore.indexes.json"
---

# Firestore

Regla obligatoria. Si crees que no encaja en un caso concreto, pregunta antes de saltártela.

- **Siempre** separa el DTO (`freezed` + `json_serializable`, con convertidores `Timestamp` ↔ `DateTime`) de la entidad, con un mapeador entre ambos. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 1)
- **Siempre** traduce `FirebaseException` → `Failure` en el repositorio; nada de Firebase llega a `presentation`. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 2)
- **Nunca** abras un listener por jugador o por widget: uno por colección y partida, compartido por providers `autoDispose`. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 3)
- **Siempre** une al jugador eligiendo el primer hueco libre y creándolo con `set`; si hay carrera, reintenta con el siguiente. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 4)
- **Siempre** guarda la corrección (`edited = true`) y su documento de `edits` en un mismo `WriteBatch`. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 5)
- **Siempre** usa `FieldValue.serverTimestamp()` en `submittedAt`, `editedAt` y `joinedAt`; nunca el reloj del móvil. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 6)
- **Siempre** avanza la ronda dentro de la transacción del último envío (leer la partida y las puntuaciones de los demás `activeSlots` → escribir → avanzar o finalizar); nunca en un proceso aparte. → [DT 8.4](../../docs/design/technical-design.md#84-avance-de-ronda-y-reglas-de-seguridad-afectadas)
- **Siempre** genera el código de invitación en el dominio (sin 0/O/1/I) y reintenta si colisiona. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 8)
- **Siempre** calcula `expiresAt` en el dominio (24 h, renovado en cada avance y al finalizar), también en `players` y `scores`. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 9)
- **Siempre** añade o actualiza su test en el emulador con cada cambio en `firestore.rules`, con los casos permitidos y denegados. → [DT 8.3](../../docs/design/technical-design.md#83-reglas-de-la-capa-de-datos) (regla 10) · [DT 8.4](../../docs/design/technical-design.md#84-avance-de-ronda-y-reglas-de-seguridad-afectadas)
- **Nunca** permitas listar partidas, modificar `rules` fuera de `lobby` ni editar o borrar `edits`. → [DF 8](../../docs/design/functional-design.md#8-seguridad-propuesta-técnica)
- **Excepción aceptada:** el `firestore.rules` provisional que lo deniega todo no lleva test. El primer `firestore-change` con reglas reales decide la herramienta de pruebas y añade los tests (ver "Pendiente" en `.claude/context/testing.md`).
