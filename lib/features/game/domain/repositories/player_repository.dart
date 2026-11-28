import 'package:continental_score/features/game/domain/entities/player.dart';

/// Acceso a los jugadores de una partida (DT 8.2). Las implementaciones lanzan
/// `Failure`.
abstract interface class PlayerRepository {
  Stream<List<Player>> watchPlayers(String gameId);

  /// Ocupa el primer hueco libre con [name].
  Future<Player> join(String gameId, String name);

  /// Deja el hueco. Solo en el lobby.
  Future<void> leave(String gameId, int slot);

  /// Elimina al jugador con la partida iniciada (`removed`). Solo el anfitrión.
  Future<void> remove(String gameId, int slot);

  /// Cambia los jugadores esperados en el lobby. Solo el anfitrión.
  Future<void> setExpectedPlayers(String gameId, int expected);

  /// Reconexión: el usuario actual pasa a ocupar el hueco [slot].
  Future<void> reclaim(String gameId, int slot);
}
