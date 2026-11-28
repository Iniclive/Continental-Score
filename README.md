# Continental Score

Marcador para el juego de cartas **Continental**. Cada jugador apunta su puntuación al final de cada ronda desde su móvil, escaneando sus cartas con la cámara o introduciéndolas a mano, y la app mantiene un marcador compartido en tiempo real hasta el resumen final.

- Flutter para Android e iOS.
- Cloud Firestore y autenticación anónima de Firebase, sin Cloud Functions.
- Detector de cartas TFLite que se ejecuta en el propio móvil.

## Licencia

[AGPL-3.0](LICENSE). El detector de cartas se entrena con Ultralytics YOLO, que es AGPL-3.0, y los modelos entrenados con él se consideran obras derivadas. Publicar todo el proyecto bajo AGPL-3.0 (código, `ml/` y pesos del modelo) es la condición para usarlo gratis en un proyecto personal y abierto. Detalle en [DT 18](docs/design/technical-design.md#18-licencia-del-proyecto-y-publicación-en-tiendas).

## Requisitos de desarrollo

- Git, y Flutter (canal stable) con el SDK de Android y un emulador de Android.
- VS Code con las extensiones recomendadas del repositorio (`.vscode/extensions.json`).
- Node.js, Firebase CLI (`firebase`) y FlutterFire CLI (`flutterfire`).
- JDK 21 o superior en el `PATH`: lo exigen los emuladores de Firebase.
- GitHub CLI (`gh`), para los issues y las PR.
- iOS necesita un Mac con Xcode; no se puede compilar desde Windows.

Versiones mínimas ([DT 16.2](docs/design/technical-design.md#162-pendientes-que-se-resolverán-durante-el-desarrollo)): Android `minSdk` 24 e iOS 15.0. Son las que exigen los paquetes `firebase_*` y coinciden con las de Flutter 3.50. Se revisarán al añadir los paquetes de la fase 2.

## Primera vez

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutterfire configure
```

`flutterfire configure` vincula el proyecto de Firebase y genera `lib/firebase_options.dart`. Los identificadores de la app son provisionales: si cambian, hay que volver a ejecutarlo.

## Arrancar

- **VS Code:** pulsa F5 con la configuración **"Continental (emuladores)"**. Arranca `build_runner watch` y los emuladores de Auth y Firestore, y lanza la app contra ellos. Con un móvil físico, usa **"Continental (Firebase real)"**.
- **Fuera de VS Code:** ejecuta `scripts/start.ps1`; acepta `-Device <id>` para elegir el dispositivo. Para cerrarlo todo, `scripts/stop.ps1`.

Los emuladores usan los puertos 9099 (Auth) y 8080 (Firestore) y guardan sus datos en `.emulator-data/` al cerrarse.

## Verificación

Lo mismo que ejecuta la CI ([DT 14.1](docs/design/technical-design.md#141-estrategia-de-pruebas)):

```sh
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Diseño

Los documentos de diseño están en [`docs/design/`](docs/design/):

- [Diseño funcional](docs/design/functional-design.md) (DF)
- [Diseño técnico Flutter](docs/design/technical-design.md) (DT)
- [Diseño visual y pantallas](docs/design/visual-design.md) (DV)
