---
name: verify
description: >
  Ejecuta la verificación completa del proyecto (build_runner, formato, análisis y tests) e informa del resultado.
  Úsalo con /verify, tras cada cambio y desde los demás skills.
---

# Verificar

Ejecuta en este orden desde la raíz del repo (DT 14.1):

1. `dart run build_runner build --delete-conflicting-outputs`. Si falla, para: el resto depende del código generado.
2. `dart format --output=none --set-exit-if-changed .`
3. `flutter analyze`
4. `flutter test`
5. Si hay pruebas de reglas de Firestore, ejecútalas contra el emulador: `firebase emulators:exec --only firestore "<comando de las pruebas>"`.

Informa con una tabla: paso · **OK** o **FALLO** · error resumido (archivo:línea y mensaje). Nunca desactives, saltes ni borres tests o lints para ponerlo en verde.
