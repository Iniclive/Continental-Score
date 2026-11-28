import 'dart:math';

import 'package:continental_score/core/constants/invite_code_format.dart';
import 'package:continental_score/features/game/domain/services/invite_code_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InviteCodeGenerator', () {
    test('codes have the format length and only use the alphabet', () {
      final generate = InviteCodeGenerator(random: Random(1));

      for (var i = 0; i < 200; i++) {
        final code = generate();
        expect(code, hasLength(InviteCodeFormat.length));
        for (final char in code.split('')) {
          expect(InviteCodeFormat.alphabet, contains(char));
        }
      }
    });

    test('the same seed gives the same codes', () {
      final a = InviteCodeGenerator(random: Random(42));
      final b = InviteCodeGenerator(random: Random(42));

      expect([a(), a(), a()], [b(), b(), b()]);
    });

    test('codes vary between calls', () {
      final generate = InviteCodeGenerator(random: Random(7));
      final codes = {for (var i = 0; i < 50; i++) generate()};

      expect(codes.length, greaterThan(45));
    });

    test('works with the default secure random', () {
      expect(InviteCodeGenerator()(), hasLength(InviteCodeFormat.length));
    });
  });
}
