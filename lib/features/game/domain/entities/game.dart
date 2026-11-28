import 'package:continental_score/features/game/domain/entities/game_rules.dart';
import 'package:continental_score/features/game/domain/entities/game_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'game.freezed.dart';

/// Partida (DF 7). Su [id] es el código de invitación.
@freezed
abstract class Game with _$Game {
  const factory Game({
    required String id,
    required String hostUid,
    required String hostName,
    required GameStatus status,

    /// Ronda en curso. Al terminar la partida vale `totalRounds + 1`, para que
    /// la última ronda cuente como "anterior" a efectos de corrección.
    required int currentRound,

    /// Jugadores esperados (de 2 a 8); el anfitrión lo cambia en el lobby.
    required int expectedPlayers,

    /// Huecos que cuentan para el avance de ronda (sin los eliminados).
    required List<int> activeSlots,
    required GameRules rules,
    DateTime? createdAt,
    DateTime? expiresAt,

    /// Partida nueva creada al repetir esta.
    String? nextGameId,
  }) = _Game;

  const Game._();

  int get totalRounds => rules.rounds.length;
}
