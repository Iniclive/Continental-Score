/// Resultado de enviar una puntuación (DT 8.4).
enum SubmitResult {
  /// Guardada; aún faltan puntuaciones en la ronda.
  submitted,

  /// Era la última de la ronda: se ha pasado a la siguiente.
  roundAdvanced,

  /// Era la última de la última ronda: la partida ha terminado.
  gameFinished,
}
