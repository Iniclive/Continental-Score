import 'package:continental_score/features/game/domain/entities/game.dart';
import 'package:continental_score/features/game/domain/entities/new_game.dart';

/// Acceso a la partida (DT 8.2). Las implementaciones lanzan `Failure`.
abstract interface class GameRepository {
  Stream<Game> watchGame(String gameId);

  /// Crea la partida y devuelve su código, que es también su identificador.
  Future<String> createGame(NewGame newGame);

  /// Pasa la partida de `lobby` a `playing`. Solo el anfitrión.
  Future<void> startGame(String gameId);

  /// Crea la revancha y devuelve el identificador de la nueva partida.
  Future<String> repeatGame(String gameId);
}
