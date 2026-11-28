import 'package:continental_score/features/game/domain/entities/bonus_mode.dart';
import 'package:continental_score/features/game/domain/entities/game.dart';
import 'package:continental_score/features/game/domain/entities/game_rules.dart';
import 'package:continental_score/features/game/domain/entities/game_status.dart';
import 'package:continental_score/features/game/domain/entities/go_out_bonus.dart';
import 'package:continental_score/features/game/domain/entities/round_contract.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Game', () {
    test('totalRounds is the number of round contracts', () {
      const game = Game(
        id: 'ABC234',
        hostUid: 'host',
        hostName: 'Laura',
        status: GameStatus.lobby,
        currentRound: 1,
        expectedPlayers: 4,
        activeSlots: [1],
        rules: GameRules(
          cardValues: {},
          goOutBonus: GoOutBonus(mode: BonusMode.fixed, step: 10),
          rounds: [
            RoundContract(round: 1, contract: 'Dos tríos'),
            RoundContract(round: 2, contract: 'Un trío y una escalera'),
            RoundContract(round: 3, contract: 'Dos escaleras'),
          ],
        ),
      );

      expect(game.totalRounds, 3);
    });
  });
}
