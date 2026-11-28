---
name: commit
description: >
  Cierra una tarea con un commit revisado: simplifica, verifica, pasa el subagente reviewer y hace commit
  (directo si es pequeño; con resumen y OK si es normal). Úsalo al terminar una tarea o con /commit.
---

# Commit

1. **Simplificar:** `/simplify` sobre el código generado en esta tarea.
2. **Verificar:** `/verify`. Si falla, no sigas.
3. **Revisar:** lanza el subagente `reviewer` sobre el diff de la tarea. Corrige los **bloqueantes** y vuelve al paso 2.
4. **Clasificar** según la definición de "Cambio pequeño" de `CLAUDE.md`:
   - **Pequeño:** commit directo en su rama y me lo dices en una línea.
   - **Normal:** me enseñas un **resumen de revisión** y esperas mi OK:
     - Rama y mensaje de commit propuesto (prefijo de DT 14.2 en inglés y descripción en español).
     - Qué se ha hecho y por qué, con la sección de diseño que lo cubre.
     - Archivos tocados, agrupados por capa.
     - Resultado de `/verify` y avisos del `reviewer`.
     - Riesgos o decisiones que debo validar.
5. **Al terminar la tarea:** propón push y PR a `main` con el resumen como descripción, y espera mi OK. Nunca hagas merge.

Nunca hagas commit en `main`: el hook `guard-main` lo bloquea.
