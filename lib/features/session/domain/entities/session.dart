import 'package:continental_score/features/session/domain/entities/active_game.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'session.freezed.dart';

/// Identidad del dispositivo (DF 8): el usuario anónimo de Firebase y, si la
/// hay, la partida en la que estaba.
@freezed
abstract class Session with _$Session {
  const factory Session({required String uid, ActiveGame? activeGame}) =
      _Session;
}
