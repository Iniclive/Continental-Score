---
name: plan-phase
description: >
  Propone el milestone y los issues de GitHub de una fase del plan de DT 15 y, tras el OK, los crea con gh.
  Se invoca a mano con /plan-phase <n>.
disable-model-invocation: true
---

# Planificar una fase

Fase: `$ARGUMENTS`. Si falta, pregúntala.

1. **Leer:** la fila de la fase en DT 15 (y en DF 9), el orden recomendado si lo hay, y las secciones de diseño que cubre.
2. **Revisar lo que ya existe** para no duplicar: `gh api repos/{owner}/{repo}/milestones` y `gh issue list --state all`.
3. **Proponer:**
   - **Milestone:** título (`Fase <n>: <nombre>`) y descripción breve.
   - **Issues**, en orden de trabajo: título, descripción breve, sección de diseño (con enlace) y criterio de terminado.
4. **Enséñamelo y espera OK.** No crees nada sin él.
5. **Con OK:** crea el milestone (`gh api repos/{owner}/{repo}/milestones -f title=… -f description=…`) y cada issue (`gh issue create --title … --body … --milestone …`). Devuelve los enlaces creados.
