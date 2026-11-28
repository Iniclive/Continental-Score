/// Errores de la app (DT 9.4). Los lanzan los repositorios y la UI los traduce
/// con un `switch` exhaustivo.
///
/// Todas las subclases viven en este archivo: Dart exige que las de una clase
/// `sealed` estén en su misma librería.
sealed class Failure implements Exception {
  const Failure();
}

/// La partida no existe o ya ha caducado.
final class GameNotFound extends Failure {
  const GameNotFound();
}

/// La partida ya tiene todos los jugadores.
final class GameFull extends Failure {
  const GameFull();
}

/// La partida ya ha empezado.
final class GameAlreadyStarted extends Failure {
  const GameAlreadyStarted();
}

/// Ya hay un jugador con ese nombre en la partida.
final class NameTaken extends Failure {
  const NameTaken();
}

/// Las reglas de seguridad de Firestore han rechazado la operación.
final class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure();
}

/// No hay conexión o Firestore no responde.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Cualquier otro error inesperado.
final class UnknownFailure extends Failure {
  const UnknownFailure();
}
