import 'package:continental_score/features/game/domain/entities/bonus_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'go_out_bonus.freezed.dart';

/// Regla del bono por cerrar sin cartas (DF 4.2). [step] es la cantidad base
/// (10); no se puede editar en la v1, pero se guarda para hacerlo más adelante.
@freezed
abstract class GoOutBonus with _$GoOutBonus {
  const factory GoOutBonus({required BonusMode mode, required int step}) =
      _GoOutBonus;
}
