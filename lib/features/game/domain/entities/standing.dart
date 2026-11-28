import 'package:continental_score/features/game/domain/entities/score_round_breakdown.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'standing.freezed.dart';

/// Fila de la clasificación de un jugador (DT 9.2).
@freezed
abstract class Standing with _$Standing {
  const factory Standing({
    required int slot,
    required String playerName,

    /// Suma de los puntos de cartas y los bonos de todas las rondas.
    required int total,

    /// Desglose por ronda, ordenado por número de ronda.
    required List<ScoreRoundBreakdown> rounds,

    /// Eliminado por el anfitrión ("Retirado").
    @Default(false) bool removed,

    /// Posición con empates (1, 2, 2, 4). Es nula para los eliminados, que no
    /// pueden ganar. Los ganadores son los que tienen `position == 1`.
    int? position,
  }) = _Standing;
}
