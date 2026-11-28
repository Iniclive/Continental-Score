import 'package:continental_score/features/game/domain/entities/game_rules.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'new_game.freezed.dart';

/// Datos para crear una partida (`GameRepository.createGame`, DT 8.2). El
/// identificador del anfitrión lo pone la capa de datos a partir de la sesión.
@freezed
abstract class NewGame with _$NewGame {
  const factory NewGame({
    required String hostName,
    required int expectedPlayers,
    required GameRules rules,
  }) = _NewGame;
}
