import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:continental_score/app.dart';
import 'package:continental_score/features/session/presentation/providers/session_providers.dart';
import 'package:continental_score/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Con `--dart-define=USE_FIREBASE_EMULATOR=true`, la app usa los emuladores locales.
const _useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
const _authEmulatorPort = 9099;
const _firestoreEmulatorPort = 8080;

/// Inicializa Firebase y arranca la app dentro de un `ProviderScope` (DT 4).
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useFirebaseEmulator) {
    await _connectToEmulators();
  }

  final container = ProviderContainer();
  // La sesión anónima se lanza ya, pero sin esperarla: la pantalla de inicio
  // no la necesita, y la primera vez sin red la app no se queda bloqueada.
  // Las pantallas que necesitan el uid esperan a `sessionProvider`.
  container.read(sessionProvider);
  runApp(UncontrolledProviderScope(container: container, child: const App()));
}

Future<void> _connectToEmulators() async {
  // Los plugins traducen 'localhost' a 10.0.2.2 en Android (automaticHostMapping),
  // que es como el emulador de Android llega al equipo.
  const host = 'localhost';
  await FirebaseAuth.instance.useAuthEmulator(host, _authEmulatorPort);
  FirebaseFirestore.instance.useFirestoreEmulator(host, _firestoreEmulatorPort);
}
