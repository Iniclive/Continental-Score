---
description: Protege la estructura, el idioma y la integridad de los tests.
paths:
  - "test/**"
  - "integration_test/**"
---

# Tests

Regla obligatoria. Si crees que no encaja en un caso concreto, pregunta antes de saltártela.

- **Siempre** haz que `test/` espeje `lib/`: `lib/a/b.dart` → `test/a/b_test.dart`. → [DT 4](../../docs/design/technical-design.md#4-estructura-de-carpetas)
- **Siempre** escribe los nombres de `test` y `group` en inglés y los comentarios en español. → [CLAUDE.md](../../CLAUDE.md) ("Idioma")
- **Nunca** saltes (`skip`), desactives, comentes ni borres un test para pasar la verificación; si un test está mal, dilo y pregunta. → [CLAUDE.md](../../CLAUDE.md) ("CRÍTICO: verificación tras cada cambio")
- **Siempre** prioriza el cálculo de puntuación y las reglas de seguridad. → [DT 14.1](../../docs/design/technical-design.md#141-estrategia-de-pruebas)
- **Siempre** cubre en `StandingsCalculator` el bono fijo e incremental, los cierres, los empates 1-2-2-4 y los jugadores eliminados. → [DT 9.2](../../docs/design/technical-design.md#92-cálculo-de-totales-puro-y-probado)
- **Siempre** sustituye los repositorios con `ProviderScope(overrides: [...])`, sin cambiar el código de producción para probarlo. → [DT 3.2](../../docs/design/technical-design.md#32-dónde-viven-los-providers)
- **Siempre** usa `mocktail` para los dobles, `fake_cloud_firestore` para los datos y `FakeCardDetector` para el escáner. → [DT 14.1](../../docs/design/technical-design.md#141-estrategia-de-pruebas) · [DT 10.1](../../docs/design/technical-design.md#101-diseño)
- **Siempre** prueba las pantallas en carga, error, datos y vacío, y las listas con texto grande. → [DT 14.1](../../docs/design/technical-design.md#141-estrategia-de-pruebas) · [DT 11.2](../../docs/design/technical-design.md#112-responsive-y-accesibilidad)
- **Siempre** acompaña los cambios de reglas de Firestore de pruebas en el emulador, incluido el envío simultáneo de los dos últimos jugadores. → [DT 8.4](../../docs/design/technical-design.md#84-avance-de-ronda-y-reglas-de-seguridad-afectadas)
