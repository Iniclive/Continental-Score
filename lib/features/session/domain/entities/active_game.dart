import 'package:freezed_annotation/freezed_annotation.dart';

part 'active_game.freezed.dart';

/// Partida en la que está el usuario en este dispositivo, guardada para poder
/// volver a ella al reabrir la app (DF 5.10).
@freezed
abstract class ActiveGame with _$ActiveGame {
  const factory ActiveGame({required String gameId, required int slot}) =
      _ActiveGame;
}
