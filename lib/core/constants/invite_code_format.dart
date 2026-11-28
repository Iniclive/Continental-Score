/// Formato del código corto de invitación (DF 5.2).
abstract final class InviteCodeFormat {
  /// Número de caracteres del código.
  static const int length = 6;

  /// Letras mayúsculas y cifras sin los caracteres confusos 0, O, 1 e I.
  static const String alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
}
