---
name: design-change
description: >
  Gestiona un cambio en una decisión de diseño (DF, DT o DV). Úsalo cuando se pida cambiar el diseño, cuando algo
  contradiga el diseño o cuando una implementación no encaje con los documentos de docs/design/.
---

# Cambio de diseño

1. **Para la implementación:** no escribas más código que dependa de esa decisión.
2. **Plantéame:**
   - Qué dice el diseño, con enlace a la sección.
   - Qué problema hay al implementarlo.
   - Qué cambio propones y a qué afecta (documentos, context, reglas, código).
3. **Espera mi OK.** Sin él, no cambies nada.
4. **Con OK, en la misma rama, en este orden:**
   1. El documento de `docs/design/`, y los otros dos si hay que mantener la serie sincronizada.
   2. El context afectado de `.claude/context/`, comprobando que sus enlaces siguen apuntando a títulos existentes.
   3. La regla de `.claude/rules/`, si aplica.
   4. El código.
5. Todo va en la misma PR. `/verify` y `/commit`; es un cambio normal porque toca `.claude/`.
