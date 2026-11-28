import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'score_round_breakdown.freezed.dart';

/// Una ronda del desglose de un jugador en la clasificación (DT 6.2).
@freezed
abstract class ScoreRoundBreakdown with _$ScoreRoundBreakdown {
  const factory ScoreRoundBreakdown({
    required int round,
    required int cardPoints,

    /// Bono por cerrar sin cartas: 0 o negativo.
    required int bonus,
    required RoundOutcome outcome,
    required bool edited,
  }) = _ScoreRoundBreakdown;

  const ScoreRoundBreakdown._();

  /// Puntos de la ronda: cartas más bono.
  int get points => cardPoints + bonus;
}
