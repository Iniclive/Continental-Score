---
name: new-feature
description: >
  Implementa una funcionalidad nueva capa a capa (dominio, datos y presentación) siguiendo el diseño.
  Úsalo para implementar, añadir una feature, una nueva funcionalidad o un caso de uso.
---

# Nueva feature

Antes de empezar, lee "CRÍTICO: antes de implementar" en `CLAUDE.md` y el context del área en `.claude/context/`. Las reglas de `.claude/rules/` se cargan al tocar sus rutas.

1. **Acotar** (5-10 líneas): sección de diseño (DF/DT/DV, con enlace), feature según DT 4.2, capas y archivos afectados, y qué queda fuera. Si falta una decisión de diseño, pregunta.
2. **Plan:** archivos por capa. Espera OK en los casos sensibles de `CLAUDE.md`.
3. **Rama:** `git switch main`, `git pull --ff-only` y `git switch -c feature/<short-name>`.
4. **Dominio:** entidades, interfaz de repositorio y casos de uso. En la lógica de negocio, **primero el test**, que debe fallar, y después el código.
5. **Datos:** DTO, mapeador, repositorio y cableado en `data/providers/`, con sus tests en el mismo paso. Si cambia el acceso a Firestore o sus reglas, sigue `firestore-change`.
6. **Presentación:** cada pantalla con `new-screen`.
7. `/verify` hasta verde.
8. `/commit`.
