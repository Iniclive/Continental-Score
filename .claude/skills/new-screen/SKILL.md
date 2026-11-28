---
name: new-screen
description: >
  Crea o modifica una pantalla o un widget a partir de su maqueta de DV 5.
  Úsalo cuando la tarea hable de pantalla, widget, UI, maqueta, vista o interfaz.
---

# Nueva pantalla

Lee `.claude/context/visual-design.md`. La regla `widgets-and-styles` se carga al tocar `presentation/`, `shared/` o `core/theme/`.

1. **Origen:** la maqueta de la pantalla en DV 5.x y su tabla en el mapa de widgets de DT 6.3 (tipo de cada widget y dónde vive).
2. **Pantalla smart** en `presentation/screens/`: lee el estado de los providers y gestiona los efectos con `ref.listen`. **Widgets dumb** en `presentation/widgets/` o `shared/widgets/`: solo pintan lo que reciben por constructor.
3. **Ruta** como constante de `Routes` en `core/router/routes.dart` (DT 7.2); nunca cadenas sueltas.
4. **Textos** nuevos en `lib/l10n/app_es.arb`, reutilizando las claves de DV 6.
5. **Estados** de carga, error y vacío con `AsyncValueView`.
6. **Comprobación:** sin overflow a 360 dp ni con texto grande; zonas táctiles de 48 dp; `Semantics` en los iconos sin texto.
7. **Test de widget**, en el mismo paso que el código, con `ProviderScope(overrides: …)`: los dumb con sus parámetros; la pantalla en carga, error, datos y vacío.
8. `/verify`.
