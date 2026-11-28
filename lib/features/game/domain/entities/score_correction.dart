import 'package:continental_score/features/game/domain/entities/card_value.dart';
import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'score_correction.freezed.dart';

/// Nuevos valores de una puntuación ya enviada (`ScoreRepository.correct`,
/// DT 8.2 y 8.3). La ronda y el hueco identifican la puntuación y no cambian.
@freezed
abstract class ScoreCorrection with _$ScoreCorrection {
  const factory ScoreCorrection({
    required int round,
    required int slot,
    required int cardPoints,
    required Map<CardValue, int> cards,
    required RoundOutcome outcome,
  }) = _ScoreCorrection;
}
