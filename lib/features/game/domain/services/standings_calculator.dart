import 'package:continental_score/features/game/domain/entities/bonus_mode.dart';
import 'package:continental_score/features/game/domain/entities/game_rules.dart';
import 'package:continental_score/features/game/domain/entities/go_out_bonus.dart';
import 'package:continental_score/features/game/domain/entities/player.dart';
import 'package:continental_score/features/game/domain/entities/player_status.dart';
import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:continental_score/features/game/domain/entities/score.dart';
import 'package:continental_score/features/game/domain/entities/score_round_breakdown.dart';
import 'package:continental_score/features/game/domain/entities/standing.dart';

/// Calcula la clasificación a partir de las reglas, los jugadores y las
/// puntuaciones (DF 7, DT 9.2). Es el único sitio con el criterio de bonos y
/// empates: la pantalla de juego y el resumen final no lo reimplementan.
class StandingsCalculator {
  const StandingsCalculator();

  /// Bono de una ronda: solo si se cerró sin cartas. Es `-step` en modo fijo
  /// y `-step × ronda` en modo incremental.
  int bonusFor(Score score, GoOutBonus rule) {
    if (score.outcome != RoundOutcome.closedClean) return 0;
    return switch (rule.mode) {
      BonusMode.none => 0,
      BonusMode.fixed => -rule.step,
      BonusMode.scaled => -rule.step * score.round,
    };
  }

  /// Clasificación completa: los jugadores activos de menor a mayor total,
  /// con posiciones y empates, y después los eliminados, sin posición. A
  /// igual total se ordena por hueco, solo para el orden visual. Las
  /// puntuaciones de huecos sin jugador se ignoran.
  List<Standing> calculate({
    required GameRules rules,
    required List<Player> players,
    required List<Score> scores,
  }) {
    final standings = [
      for (final player in players)
        _standingFor(
          player,
          scores.where((score) => score.slot == player.slot),
          rules.goOutBonus,
        ),
    ]..sort(_byTotalThenSlot);

    return [
      ...assignPositions(standings.where((s) => !s.removed).toList()),
      ...standings.where((s) => s.removed),
    ];
  }

  /// Posiciones con empates: los empatados comparten posición y se salta la
  /// siguiente (1, 2, 2, 4). [sortedByTotal] debe venir ordenada por total.
  List<Standing> assignPositions(List<Standing> sortedByTotal) {
    final result = <Standing>[];
    for (var i = 0; i < sortedByTotal.length; i++) {
      final current = sortedByTotal[i];
      final position = (i > 0 && current.total == result[i - 1].total)
          ? result[i - 1].position
          : i + 1;
      result.add(current.copyWith(position: position));
    }
    return result;
  }

  Standing _standingFor(
    Player player,
    Iterable<Score> scores,
    GoOutBonus rule,
  ) {
    final rounds = [
      for (final score in scores)
        ScoreRoundBreakdown(
          round: score.round,
          cardPoints: score.cardPoints,
          bonus: bonusFor(score, rule),
          outcome: score.outcome,
          edited: score.edited,
        ),
    ]..sort((a, b) => a.round.compareTo(b.round));

    return Standing(
      slot: player.slot,
      playerName: player.name,
      total: rounds.fold(0, (sum, round) => sum + round.points),
      rounds: rounds,
      removed: player.status == PlayerStatus.removed,
    );
  }

  static int _byTotalThenSlot(Standing a, Standing b) {
    final byTotal = a.total.compareTo(b.total);
    return byTotal != 0 ? byTotal : a.slot.compareTo(b.slot);
  }
}
