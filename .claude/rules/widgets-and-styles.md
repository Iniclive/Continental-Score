---
description: Protege el tema centralizado, los textos en ARB, el buen uso de widgets y Riverpod, los estados de pantalla y la accesibilidad.
paths:
  - "lib/**/presentation/**"
  - "lib/shared/**"
  - "lib/core/theme/**"
---

# Widgets y estilos

Regla obligatoria. Si crees que no encaja en un caso concreto, pregunta antes de saltártela.

- **Nunca** escribas colores, tamaños de fuente, márgenes, radios ni duraciones literales: usa `Theme.of(context)`, `GameColors`, `AppSpacing`, `AppRadius` y `AppDurations`. → [DT 11.1](../../docs/design/technical-design.md#111-tema) · [DV 3.2](../../docs/design/visual-design.md#32-tokens-de-diseño-coretheme)
- **Siempre** usa figuras tabulares en puntuaciones, contadores, temporizadores, códigos y desgloses. → [DV 3.1](../../docs/design/visual-design.md#31-escala-tipográfica-texttheme)
- **Nunca** pongas textos literales en widgets: usa `AppLocalizations.of(context)`. → [DT 11.3](../../docs/design/technical-design.md#113-localización)
- **Siempre** usa `const` cuando se pueda y extrae los widgets a clases, no a métodos `_build…`. → [DT 13.2](../../docs/design/technical-design.md#132-widgets)
- **Siempre** divide un `build` de más de ~50-80 líneas o con más de 3-4 niveles de anidamiento. → [DT 6.1](../../docs/design/technical-design.md#61-principios)
- **Siempre** pasa a los widgets dumb los datos y callbacks por constructor, sin Riverpod; los smart usan `ConsumerWidget`. → [DT 6.1](../../docs/design/technical-design.md#61-principios)
- **Nunca** hagas trabajo pesado en `build`: los cálculos derivados van en providers. → [DT 13.6](../../docs/design/technical-design.md#136-rendimiento)
- **Siempre** usa `ref.watch` en `build`, `ref.read` en callbacks y `ref.listen` para efectos (navegar, `SnackBar`, vibrar); nunca efectos dentro de `build`. Usa `select` para observar solo lo necesario. → [DT 13.3](../../docs/design/technical-design.md#133-estado)
- **Siempre** muestra los estados de carga, error y vacío con `AsyncValueView` en toda pantalla conectada. → [DV 4.2](../../docs/design/visual-design.md#42-estados-globales-asyncvalueviewt)
- **Siempre** pon como mucho una acción primaria por pantalla, según la jerarquía primaria / secundaria / terciaria. → [DV 4.1](../../docs/design/visual-design.md#41-jerarquía-de-acciones-en-pantalla)
- **Siempre** garantiza zonas táctiles de 48 × 48 dp como mínimo y `Semantics` en iconos sin texto. → [DV 4.3](../../docs/design/visual-design.md#43-reglas-de-diseño-responsivo-y-accesibilidad) · [DT 11.2](../../docs/design/technical-design.md#112-responsive-y-accesibilidad)
- **Siempre** comprueba que la pantalla funciona a 360 dp y con texto grande, sin overflow. → [DV 4.3](../../docs/design/visual-design.md#43-reglas-de-diseño-responsivo-y-accesibilidad)
- **Siempre** usa `ListView.builder` en las listas, `ValueKey` donde importe la identidad y libera los controladores en `dispose`. → [DT 13.2](../../docs/design/technical-design.md#132-widgets)
- **Nunca** escribas rutas como cadenas sueltas: usa las de `routes.dart`. → [DT 7.2](../../docs/design/technical-design.md#72-reglas)
