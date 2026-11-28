import 'package:continental_score/core/theme/app_sizes.dart';
import 'package:continental_score/core/theme/app_theme.dart';
import 'package:continental_score/core/theme/game_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Valores de la tabla de DV 2.2: rol → (claro, oscuro).
  final roles = <String, (Color Function(ColorScheme), int, int)>{
    'primary': ((s) => s.primary, 0xFF1B5E3A, 0xFF88D6A7),
    'onPrimary': ((s) => s.onPrimary, 0xFFFFFFFF, 0xFF00391E),
    'primaryContainer': ((s) => s.primaryContainer, 0xFFB8F1CC, 0xFF00522E),
    'onPrimaryContainer': ((s) => s.onPrimaryContainer, 0xFF002110, 0xFFB8F1CC),
    'secondary': ((s) => s.secondary, 0xFFB71C1C, 0xFFFFB4AB),
    'onSecondary': ((s) => s.onSecondary, 0xFFFFFFFF, 0xFF690005),
    'secondaryContainer': ((s) => s.secondaryContainer, 0xFFFFDAD6, 0xFF93000A),
    'onSecondaryContainer': (
      (s) => s.onSecondaryContainer,
      0xFF410002,
      0xFFFFDAD6,
    ),
    'surface': ((s) => s.surface, 0xFFFAF8F5, 0xFF101512),
    'surfaceContainerLow': (
      (s) => s.surfaceContainerLow,
      0xFFF3F0EB,
      0xFF161D19,
    ),
    'surfaceContainer': ((s) => s.surfaceContainer, 0xFFECE8E1, 0xFF1C2420),
    'surfaceContainerHigh': (
      (s) => s.surfaceContainerHigh,
      0xFFE4DFD7,
      0xFF252E29,
    ),
    'onSurface': ((s) => s.onSurface, 0xFF1A1C19, 0xFFE2E3DE),
    'onSurfaceVariant': ((s) => s.onSurfaceVariant, 0xFF414942, 0xFFC1C9C0),
    'outline': ((s) => s.outline, 0xFF717971, 0xFF8B938B),
    'outlineVariant': ((s) => s.outlineVariant, 0xFFC1C9C0, 0xFF414942),
    'error': ((s) => s.error, 0xFFBA1A1A, 0xFFFFB4AB),
  };

  group('AppTheme color scheme', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    test('uses Material 3 with the right brightness', () {
      expect(light.useMaterial3, isTrue);
      expect(light.colorScheme.brightness, Brightness.light);
      expect(dark.colorScheme.brightness, Brightness.dark);
    });

    for (final MapEntry(key: role, value: (read, lightValue, darkValue))
        in roles.entries) {
      test('$role matches the design in light and dark', () {
        expect(read(light.colorScheme), Color(lightValue));
        expect(read(dark.colorScheme), Color(darkValue));
      });
    }

    test('buttons are at least 48 x 48 dp', () {
      const minimum = Size.square(AppSizes.minTouchTarget);
      for (final theme in [light, dark]) {
        final styles = [
          theme.filledButtonTheme.style,
          theme.outlinedButtonTheme.style,
          theme.textButtonTheme.style,
        ];
        for (final style in styles) {
          expect(style?.minimumSize?.resolve({}), minimum);
        }
      }
    });

    test('registers GameColors for each brightness', () {
      expect(light.extension<GameColors>(), GameColors.light);
      expect(dark.extension<GameColors>(), GameColors.dark);
    });
  });

  group('AppTheme text theme', () {
    // Rol → (lectura, tamaño, peso, figuras tabulares), según DV 3.1.
    final scale =
        <String, (TextStyle? Function(TextTheme), double, FontWeight, bool)>{
          'displaySmall': ((t) => t.displaySmall, 36, FontWeight.w700, true),
          'headlineMedium': (
            (t) => t.headlineMedium,
            28,
            FontWeight.w600,
            true,
          ),
          'headlineSmall': ((t) => t.headlineSmall, 24, FontWeight.w600, false),
          'titleLarge': ((t) => t.titleLarge, 20, FontWeight.w600, false),
          'titleMedium': ((t) => t.titleMedium, 16, FontWeight.w600, true),
          'titleSmall': ((t) => t.titleSmall, 14, FontWeight.w500, false),
          'bodyLarge': ((t) => t.bodyLarge, 16, FontWeight.w400, false),
          'bodyMedium': ((t) => t.bodyMedium, 14, FontWeight.w400, true),
          'labelLarge': ((t) => t.labelLarge, 14, FontWeight.w600, false),
          'labelMedium': ((t) => t.labelMedium, 12, FontWeight.w500, true),
          'labelSmall': ((t) => t.labelSmall, 11, FontWeight.w500, true),
        };

    for (final (name, theme) in [
      ('light', AppTheme.light),
      ('dark', AppTheme.dark),
    ]) {
      for (final MapEntry(key: role, value: (read, size, weight, tabular))
          in scale.entries) {
        test('$role has the design size, weight and figures in $name', () {
          final style = read(theme.textTheme);
          expect(style?.fontSize, size);
          expect(style?.fontWeight, weight);
          final features = style?.fontFeatures ?? const <FontFeature>[];
          expect(
            features.contains(const FontFeature.tabularFigures()),
            tabular,
          );
        });
      }
    }
  });
}
