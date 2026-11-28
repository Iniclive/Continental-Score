import 'package:continental_score/core/constants/invite_code_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InviteCodeFormat', () {
    test('alphabet has no confusing characters', () {
      for (final confusing in ['0', 'O', '1', 'I']) {
        expect(InviteCodeFormat.alphabet, isNot(contains(confusing)));
      }
    });

    test('alphabet only has unique uppercase letters and digits', () {
      const alphabet = InviteCodeFormat.alphabet;
      expect(RegExp(r'^[A-Z2-9]+$').hasMatch(alphabet), isTrue);
      expect(alphabet.split('').toSet(), hasLength(alphabet.length));
    });
  });
}
