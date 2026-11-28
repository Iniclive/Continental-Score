import 'package:continental_score/features/session/domain/entities/active_game.dart';

/// Identidad anónima y partida activa del dispositivo (DT 4.2). Las
/// implementaciones lanzan `Failure`.
abstract interface class SessionRepository {
  /// Devuelve el uid del usuario anónimo. Si aún no hay sesión, la crea; si
  /// ya la hay, la reutiliza.
  Future<String> signIn();

  Future<ActiveGame?> loadActiveGame();

  Future<void> saveActiveGame(ActiveGame activeGame);

  Future<void> clearActiveGame();
}
