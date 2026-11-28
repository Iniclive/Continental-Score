/// Duraciones de las animaciones (DV 3.2).
abstract final class AppDurations {
  /// Microinteracciones, como el contador `+ / -`.
  static const Duration fast = Duration(milliseconds: 150);

  /// Despliegue de `ExpansionTile` y transiciones de estado.
  static const Duration normal = Duration(milliseconds: 250);

  /// Animaciones de entrada y transición del marco del escáner.
  static const Duration slow = Duration(milliseconds: 400);
}
