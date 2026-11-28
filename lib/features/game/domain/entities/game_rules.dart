import 'package:continental_score/features/game/domain/entities/card_value.dart';
import 'package:continental_score/features/game/domain/entities/go_out_bonus.dart';
import 'package:continental_score/features/game/domain/entities/round_contract.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'game_rules.freezed.dart';

/// Reglas de la partida, fijadas al crearla y bloqueadas al iniciarla (DF 4).
@freezed
abstract class GameRules with _$GameRules {
  const factory GameRules({
    /// Puntos de cada clase de carta (DF 4.1).
    required Map<CardValue, int> cardValues,
    required GoOutBonus goOutBonus,

    /// Rondas que se juegan, en orden: siempre las primeras N (DF 4.4).
    required List<RoundContract> rounds,
  }) = _GameRules;
}
