import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'score_edit.freezed.dart';

/// Entrada inmutable del historial de correcciones de una puntuación (DT 9.1).
@freezed
abstract class ScoreEdit with _$ScoreEdit {
  const factory ScoreEdit({
    required int previousCardPoints,
    required RoundOutcome previousOutcome,
    required int newCardPoints,
    required RoundOutcome newOutcome,
    required String editedByUid,
    DateTime? editedAt,
  }) = _ScoreEdit;
}
