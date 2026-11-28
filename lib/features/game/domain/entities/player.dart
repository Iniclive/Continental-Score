import 'package:continental_score/features/game/domain/entities/player_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'player.freezed.dart';

/// Jugador de una partida (DF 7). El [slot] es su identificador y refleja el
/// orden de unión (DT 9.1).
@freezed
abstract class Player with _$Player {
  const factory Player({
    required int slot,
    required String name,

    /// Usuario anónimo de Firebase que ocupa el hueco.
    required String uid,
    required PlayerStatus status,
    DateTime? joinedAt,
  }) = _Player;
}
