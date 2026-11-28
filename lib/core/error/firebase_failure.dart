import 'package:continental_score/core/error/failure.dart';
import 'package:firebase_core/firebase_core.dart';

/// Traduce una excepción de Firebase a [Failure] (DT 8.3, regla 2). Lo usan
/// los repositorios de `data`, para que nada de Firebase llegue a la UI.
///
/// Cubre los códigos comunes a Auth y Firestore. Los casos propios de cada
/// operación (por ejemplo, `not-found` al unirse → `GameNotFound`) los decide
/// el repositorio antes de llamar aquí.
Failure failureFromFirebase(FirebaseException exception) {
  return switch (exception.code) {
    // Auth sin red, o Firestore sin red o sin respuesta.
    'network-request-failed' ||
    'unavailable' ||
    'deadline-exceeded' => const NetworkFailure(),
    'permission-denied' => const PermissionDeniedFailure(),
    _ => const UnknownFailure(),
  };
}
