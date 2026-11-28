import 'package:continental_score/features/game/domain/entities/round_outcome.dart';
import 'package:continental_score/features/game/domain/entities/score_round_breakdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScoreRoundBreakdown', () {
    test('points add the card points and the bonus', () {
      const withCards = ScoreRoundBreakdown(
        round: 1,
        cardPoints: 25,
        bonus: 0,
        outcome: RoundOutcome.none,
        edited: false,
      );
      const clean = ScoreRoundBreakdown(
        round: 2,
        cardPoints: 0,
        bonus: -20,
        outcome: RoundOutcome.closedClean,
        edited: false,
      );

      expect(withCards.points, 25);
      expect(clean.points, -20);
    });
  });
}
