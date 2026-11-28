/// Estado de un jugador en la partida (DF 7, DF 5.11).
enum PlayerStatus {
  /// Cuenta para el avance de ronda.
  active,

  /// Eliminado por el anfitrión ("Retirado"): conserva sus puntos, va al
  /// final de la clasificación y no puede ganar.
  removed,
}
