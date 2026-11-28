import 'package:continental_score/features/game/domain/entities/bonus_mode.dart';
import 'package:continental_score/features/game/domain/entities/card_value.dart';
import 'package:continental_score/features/game/domain/entities/game_rules.dart';
import 'package:continental_score/features/game/domain/entities/go_out_bonus.dart';
import 'package:continental_score/features/game/domain/entities/player.dart';
import 'package:continental_score/features/game/domain/entities/player_status.dart';
import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:continental_score/features/game/domain/entities/score.dart';
import 'package:continental_score/features/game/domain/entities/standing.dart';
import 'package:continental_score/features/game/domain/services/standings_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const _calculator = StandingsCalculator();

GameRules _rules(BonusMode mode, {int step = 10}) => GameRules(
  cardValues: const {CardValue.ace: 20},
  goOutBonus: GoOutBonus(mode: mode, step: step),
  rounds: const [],
);

Player _player(int slot, {PlayerStatus status = PlayerStatus.active}) =>
    Player(slot: slot, name: 'P$slot', uid: 'uid$slot', status: status);

Score _score(
  int slot,
  int round,
  int cardPoints, {
  RoundOutcome outcome = RoundOutcome.none,
  bool edited = false,
}) => Score(
  round: round,
  slot: slot,
  cardPoints: cardPoints,
  cards: const {},
  outcome: outcome,
  edited: edited,
);

/// Atajo para comparar la clasificación como (hueco, total, posición).
List<(int, int, int?)> _summary(List<Standing> standings) => [
  for (final s in standings) (s.slot, s.total, s.position),
];

void main() {
  group('StandingsCalculator.bonusFor', () {
    final clean = _score(1, 3, 0, outcome: RoundOutcome.closedClean);

    test('no bonus mode gives 0', () {
      final rule = _rules(BonusMode.none).goOutBonus;
      expect(_calculator.bonusFor(clean, rule), 0);
    });

    test('fixed mode gives -step whatever the round', () {
      final rule = _rules(BonusMode.fixed).goOutBonus;
      expect(_calculator.bonusFor(clean, rule), -10);
      expect(_calculator.bonusFor(clean.copyWith(round: 7), rule), -10);
    });

    test('scaled mode gives -step times the round', () {
      final rule = _rules(BonusMode.scaled).goOutBonus;
      expect(_calculator.bonusFor(clean, rule), -30);
      expect(_calculator.bonusFor(clean.copyWith(round: 1), rule), -10);
    });

    test('uses the configured step', () {
      final rule = _rules(BonusMode.scaled, step: 5).goOutBonus;
      expect(_calculator.bonusFor(clean, rule), -15);
    });

    test('closing with cards or not closing gives no bonus', () {
      for (final mode in BonusMode.values) {
        final rule = _rules(mode).goOutBonus;
        for (final outcome in [RoundOutcome.none, RoundOutcome.closed]) {
          final score = _score(1, 3, 0, outcome: outcome);
          expect(_calculator.bonusFor(score, rule), 0, reason: '$mode');
        }
      }
    });
  });

  group('StandingsCalculator.calculate', () {
    test('adds card points and bonuses and sorts from lowest', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.fixed),
        players: [_player(1), _player(2), _player(3)],
        scores: [
          _score(1, 1, 30),
          _score(1, 2, 25),
          _score(2, 1, 0, outcome: RoundOutcome.closedClean),
          _score(2, 2, 15),
          _score(3, 1, 0, outcome: RoundOutcome.closed),
          _score(3, 2, 20),
        ],
      );

      // P1 = 55; P2 = -10 + 15 = 5; P3 = 0 + 20 = 20.
      expect(_summary(standings), [(2, 5, 1), (3, 20, 2), (1, 55, 3)]);
    });

    test('scaled bonus grows with the round', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.scaled),
        players: [_player(1)],
        scores: [
          _score(1, 1, 0, outcome: RoundOutcome.closedClean),
          _score(1, 4, 0, outcome: RoundOutcome.closedClean),
        ],
      );

      expect(standings.single.total, -50);
    });

    test('ties share the position and skip the next one (1, 2, 2, 4)', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.none),
        players: [_player(1), _player(2), _player(3), _player(4)],
        scores: [
          _score(1, 1, 10),
          _score(2, 1, 20),
          _score(3, 1, 20),
          _score(4, 1, 30),
        ],
      );

      expect(_summary(standings), [
        (1, 10, 1),
        (2, 20, 2),
        (3, 20, 2),
        (4, 30, 4),
      ]);
    });

    test('a tie for first gives several winners', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.none),
        players: [_player(1), _player(2), _player(3)],
        scores: [_score(1, 1, 10), _score(2, 1, 10), _score(3, 1, 15)],
      );

      expect(_summary(standings), [(1, 10, 1), (2, 10, 1), (3, 15, 3)]);
    });

    test('equal totals keep the join order by slot', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.none),
        players: [_player(3), _player(1), _player(2)],
        scores: const [],
      );

      expect(_summary(standings), [(1, 0, 1), (2, 0, 1), (3, 0, 1)]);
    });

    test('removed players go last, without position, even if lowest', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.none),
        players: [
          _player(1),
          _player(2, status: PlayerStatus.removed),
          _player(3),
          _player(4, status: PlayerStatus.removed),
        ],
        scores: [
          _score(1, 1, 40),
          _score(2, 1, 5),
          _score(3, 1, 30),
          _score(4, 1, 50),
        ],
      );

      expect(_summary(standings), [
        (3, 30, 1),
        (1, 40, 2),
        (2, 5, null),
        (4, 50, null),
      ]);
      expect(standings.where((s) => s.removed).map((s) => s.slot), [2, 4]);
    });

    test('a player without scores totals 0', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.fixed),
        players: [_player(1)],
        scores: const [],
      );

      expect(standings.single.total, 0);
      expect(standings.single.rounds, isEmpty);
    });

    test('ignores scores of slots without a player', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.none),
        players: [_player(1)],
        scores: [_score(1, 1, 10), _score(5, 1, 99)],
      );

      expect(_summary(standings), [(1, 10, 1)]);
    });

    test('breaks each player down by round, in order', () {
      final standings = _calculator.calculate(
        rules: _rules(BonusMode.fixed),
        players: [_player(1)],
        scores: [
          _score(1, 3, 12, edited: true),
          _score(1, 1, 0, outcome: RoundOutcome.closedClean),
          _score(1, 2, 8),
        ],
      );

      final rounds = standings.single.rounds;
      expect(rounds.map((r) => r.round), [1, 2, 3]);
      expect(rounds.map((r) => r.points), [-10, 8, 12]);
      expect(rounds.first.bonus, -10);
      expect(rounds.first.outcome, RoundOutcome.closedClean);
      expect(rounds.last.edited, isTrue);
      expect(standings.single.playerName, 'P1');
    });
  });

  group('StandingsCalculator.assignPositions', () {
    Standing standing(int slot, int total) =>
        Standing(slot: slot, playerName: 'P$slot', total: total, rounds: []);

    test('returns an empty list for no players', () {
      expect(_calculator.assignPositions(const []), isEmpty);
    });

    test('gives everyone first place when all are tied', () {
      final positions = _calculator.assignPositions([
        standing(1, 7),
        standing(2, 7),
        standing(3, 7),
      ]);

      expect(positions.map((s) => s.position), [1, 1, 1]);
    });

    test('handles several groups of ties (1, 1, 3, 3, 5)', () {
      final positions = _calculator.assignPositions([
        standing(1, 0),
        standing(2, 0),
        standing(3, 4),
        standing(4, 4),
        standing(5, 9),
      ]);

      expect(positions.map((s) => s.position), [1, 1, 3, 3, 5]);
    });
  });
}
