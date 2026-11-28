import 'package:continental_score/features/game/domain/entities/card_value.dart';
import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'score_draft.freezed.dart';

/// Puntuación lista para enviar (`ScoreRepository.submit`, DT 8.2 y 8.4).
/// [slot] puede ser de otro jugador si quien envía es el anfitrión.
@freezed
abstract class ScoreDraft with _$ScoreDraft {
  const factory ScoreDraft({
    required int round,
    required int slot,
    required int cardPoints,
    required Map<CardValue, int> cards,
    required RoundOutcome outcome,
  }) = _ScoreDraft;
}
