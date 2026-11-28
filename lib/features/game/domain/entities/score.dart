import 'package:continental_score/features/game/domain/entities/card_value.dart';
import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'score.freezed.dart';

/// Puntuación de un jugador en una ronda (DT 9.1).
@freezed
abstract class Score with _$Score {
  const factory Score({
    required int round,
    required int slot,

    /// Puntos de las cartas, sin el bono (0 si cerró).
    required int cardPoints,

    /// Detalle opcional de la mano: cuántas cartas de cada clase.
    required Map<CardValue, int> cards,
    required RoundOutcome outcome,
    DateTime? submittedAt,

    /// Se ha corregido alguna vez (muestra el lápiz sin leer el historial).
    @Default(false) bool edited,
  }) = _Score;
}
