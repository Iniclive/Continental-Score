/// Modo del bono por cerrar sin cartas (DF 4.2).
enum BonusMode {
  /// Sin bono.
  none,

  /// Bono fijo: `-step`.
  fixed,

  /// Bono incremental ("Incremental" en la UI): `-step × ronda`.
  scaled,
}
