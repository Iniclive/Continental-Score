import 'dart:math';

import 'package:continental_score/core/constants/invite_code_format.dart';

/// Genera el código corto de invitación, que es también el identificador de
/// la partida (DF 5.2, DT 8.3).
///
/// Usa `Random.secure()` para que los códigos no se puedan adivinar. Si un
/// código ya existe, la capa de datos pide otro.
class InviteCodeGenerator {
  InviteCodeGenerator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  String call() {
    const alphabet = InviteCodeFormat.alphabet;
    final buffer = StringBuffer();
    for (var i = 0; i < InviteCodeFormat.length; i++) {
      buffer.write(alphabet[_random.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }
}
