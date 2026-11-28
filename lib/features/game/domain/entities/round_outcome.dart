/// Resultado de un jugador en una ronda (DF 4.3).
enum RoundOutcome {
  /// No ha cerrado: cuentan los puntos de sus cartas.
  none,

  /// Ha cerrado la ronda: 0 puntos y sin bono.
  closed,

  /// Ha cerrado sin cartas en la jugada: 0 puntos y bono según la regla.
  closedClean,
}
