import 'package:continental_score/core/theme/game_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GameColors', () {
    test('light and dark match the design tokens', () {
      expect(GameColors.light.leaderAccent, const Color(0xFFB8860B));
      expect(GameColors.light.cleanCloseBonus, const Color(0xFF2E7D32));
      expect(GameColors.light.scannerGuideNeutral, const Color(0xB3FFFFFF));
      expect(GameColors.light.scannerGuideStable, const Color(0xFF00C853));
      expect(GameColors.light.editedWarning, const Color(0xFFED6C02));
      expect(GameColors.light.pendingStatus, const Color(0xFF717971));
      expect(GameColors.light.submittedStatus, const Color(0xFF1B5E3A));

      expect(GameColors.dark.leaderAccent, const Color(0xFFE5C158));
      expect(GameColors.dark.cleanCloseBonus, const Color(0xFF81C784));
      expect(GameColors.dark.scannerGuideNeutral, const Color(0xB3FFFFFF));
      expect(GameColors.dark.scannerGuideStable, const Color(0xFF00E676));
      expect(GameColors.dark.editedWarning, const Color(0xFFFFB74D));
      expect(GameColors.dark.pendingStatus, const Color(0xFF8B938B));
      expect(GameColors.dark.submittedStatus, const Color(0xFF88D6A7));
    });

    test('copyWith replaces only the given colors', () {
      const red = Color(0xFFFF0000);
      final copy = GameColors.light.copyWith(leaderAccent: red);

      expect(copy.leaderAccent, red);
      expect(copy.cleanCloseBonus, GameColors.light.cleanCloseBonus);
      expect(copy.submittedStatus, GameColors.light.submittedStatus);
    });

    test('lerp returns each end at 0 and 1, and itself without other', () {
      expect(
        GameColors.light.lerp(GameColors.dark, 0).leaderAccent,
        GameColors.light.leaderAccent,
      );
      expect(
        GameColors.light.lerp(GameColors.dark, 1).leaderAccent,
        GameColors.dark.leaderAccent,
      );
      expect(GameColors.light.lerp(null, 0.5), GameColors.light);
    });
  });

  group('ThemeData.gameColors', () {
    test('returns the registered extension', () {
      final custom = GameColors.light.copyWith(
        leaderAccent: const Color(0xFF000000),
      );
      final theme = ThemeData(extensions: [custom]);

      expect(theme.gameColors, custom);
    });

    test('fails loudly when the theme does not register it', () {
      expect(() => ThemeData().gameColors, throwsStateError);
    });
  });
}
