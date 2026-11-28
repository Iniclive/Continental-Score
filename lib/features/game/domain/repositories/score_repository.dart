import 'package:continental_score/features/game/domain/entities/score.dart';
import 'package:continental_score/features/game/domain/entities/score_correction.dart';
import 'package:continental_score/features/game/domain/entities/score_draft.dart';
import 'package:continental_score/features/game/domain/entities/score_edit.dart';
import 'package:continental_score/features/game/domain/entities/submit_result.dart';

/// Acceso a las puntuaciones de una partida (DT 8.2). Las implementaciones
/// lanzan `Failure`.
abstract interface class ScoreRepository {
  Stream<List<Score>> watchScores(String gameId);

  Stream<List<ScoreEdit>> watchEdits(String gameId, String scoreId);

  /// Guarda la puntuación y, si es la última pendiente de la ronda, avanza la
  /// ronda o finaliza la partida en la misma transacción (DT 8.4).
  /// `draft.slot` puede ser de otro jugador si quien envía es el anfitrión.
  Future<SubmitResult> submit(String gameId, ScoreDraft draft);

  /// Corrige una puntuación y registra el cambio en su historial (DT 8.3).
  Future<void> correct(String gameId, ScoreCorrection correction);
}
