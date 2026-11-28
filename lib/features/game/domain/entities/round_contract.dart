import 'package:freezed_annotation/freezed_annotation.dart';

part 'round_contract.freezed.dart';

/// Objetivo de una ronda, por ejemplo la 1 con "Dos tríos" (DF 4.4).
@freezed
abstract class RoundContract with _$RoundContract {
  const factory RoundContract({required int round, required String contract}) =
      _RoundContract;
}
