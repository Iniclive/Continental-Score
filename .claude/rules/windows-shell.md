---
description: Protege la compatibilidad de comandos y archivos con el entorno Windows + Git Bash del proyecto.
---

# Shell en Windows

Regla obligatoria y siempre activa. Sale del entorno, no del diseño.

- **Siempre** ejecuta los comandos con la herramienta Bash (Git Bash): rutas con `/` y sintaxis de bash.
- **Siempre** invoca los `.ps1` con `powershell -NoProfile -ExecutionPolicy Bypass -File <script>`.
- **Nunca** crees archivos ni carpetas con nombres reservados de Windows (`con`, `prn`, `aux`, `nul`, `com1`…`com9`, `lpt1`…`lpt9`), con o sin extensión, ni con los caracteres `: * ? " < > |`.
- **Siempre** mantén los finales de línea LF (`.gitattributes`); nunca conviertas archivos a CRLF.
