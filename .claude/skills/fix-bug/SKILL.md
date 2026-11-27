---
name: fix-bug
description: >
  Corrige un error empezando por un test que lo reproduzca.
  Úsalo cuando se hable de bug, error, fallo, "falla", "no funciona", excepción o comportamiento incorrecto.
---

# Corregir un bug

1. **Reproducir y describir:** pasos, resultado esperado y resultado obtenido, con la sección de diseño que define lo esperado.
2. **Localizar la capa** responsable (`domain`, `data`, `presentation` o reglas de Firestore). ¿Es nuestro o de un paquete? Si es de un paquete, dilo antes de parchear.
3. **Rama** `fix/<short-name>` desde `main` actualizado, antes de tocar archivos.
4. **Test que falle:** reproduce el bug en el test que espeja el código afectado y compruébalo en rojo.
5. **Arreglo mínimo:** sin refactors ni cambios ajenos al bug.
6. **Suite completa:** `/verify` en verde, con el test nuevo pasando.
7. `/commit`.
