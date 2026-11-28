import 'package:continental_score/features/session/domain/entities/session.dart';
import 'package:continental_score/features/session/domain/repositories/session_repository.dart';

/// Inicia la sesión anónima y recupera la partida activa guardada (DF 5.10).
class StartSessionUseCase {
  StartSessionUseCase(this._sessions);

  final SessionRepository _sessions;

  Future<Session> call() async {
    final uid = await _sessions.signIn();
    final activeGame = await _sessions.loadActiveGame();
    return Session(uid: uid, activeGame: activeGame);
  }
}
