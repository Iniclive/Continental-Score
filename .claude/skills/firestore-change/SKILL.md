---
name: firestore-change
description: >
  Cambia el acceso a Firestore: reglas de seguridad, colecciones, campos, DTO, repositorios, transacciones o índices.
  Úsalo cuando la tarea mencione firestore, reglas de seguridad, colección, transacción, batch o índice.
---

# Cambio en Firestore

Lee `.claude/context/database.md`. La regla `firestore` se carga al tocar `data/` o `firestore.rules`. Si se toca `firestore.rules`, presenta el plan y espera OK (`CLAUDE.md`).

1. **Reglas primero:** cambia `firestore.rules` y su test en el emulador, con los casos permitidos **y** los denegados de DF 8 y DT 8.4. Si afecta al avance de ronda, incluye el envío simultáneo de los dos últimos jugadores.
2. **Datos después:** DTO, mapeador y repositorio, con traducción `FirebaseException` → `Failure`, y sus tests con `fake_cloud_firestore`.
3. **Listeners:** comprueba que no se abre ninguno nuevo por widget ni por jugador; uno por colección y partida.
4. **Escrituras:** `serverTimestamp`, `expiresAt`, y lotes o transacciones según DT 8.3 y 8.4.
5. `/verify`, incluidas las pruebas de reglas en el emulador.
