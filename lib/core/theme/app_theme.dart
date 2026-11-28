import 'package:continental_score/core/theme/app_sizes.dart';
import 'package:continental_score/core/theme/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Tema Material 3 de la app, claro y oscuro (DV 2 y 3, DT 11.1).
///
/// Es el único sitio con valores de color y tipografía: los widgets los leen
/// con `Theme.of(context)` y `Theme.of(context).gameColors`.
abstract final class AppTheme {
  /// Verde tapete profundo (DV 2.1).
  static const Color primarySeed = Color(0xFF1B5E3A);

  /// Rojo carmesí de palo (DV 2.1).
  static const Color secondarySeed = Color(0xFFB71C1C);

  // Se construyen una sola vez: cada `build` de la app reutiliza la misma
  // instancia y MaterialApp no tiene que compararlas campo a campo.
  static final ThemeData light = _build(_lightScheme, GameColors.light);

  static final ThemeData dark = _build(_darkScheme, GameColors.dark);

  static ThemeData _build(ColorScheme scheme, GameColors gameColors) {
    final base = ThemeData(colorScheme: scheme);
    // Las acciones secundarias y terciarias miden al menos 48 × 48 dp
    // (DV 4.1 y 4.3). La primaria la dimensiona `PrimaryButton`.
    const minimumSize = Size.square(AppSizes.minTouchTarget);
    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: minimumSize),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: minimumSize),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minimumSize),
      ),
      extensions: [gameColors],
    );
  }

  // Los roles de la tabla de DV 2.2 se fijan; el resto los genera Material a
  // partir de la semilla.
  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: primarySeed,
    primary: primarySeed,
    onPrimary: const Color(0xFFFFFFFF),
    primaryContainer: const Color(0xFFB8F1CC),
    onPrimaryContainer: const Color(0xFF002110),
    secondary: secondarySeed,
    onSecondary: const Color(0xFFFFFFFF),
    secondaryContainer: const Color(0xFFFFDAD6),
    onSecondaryContainer: const Color(0xFF410002),
    surface: const Color(0xFFFAF8F5),
    surfaceContainerLow: const Color(0xFFF3F0EB),
    surfaceContainer: const Color(0xFFECE8E1),
    surfaceContainerHigh: const Color(0xFFE4DFD7),
    onSurface: const Color(0xFF1A1C19),
    onSurfaceVariant: const Color(0xFF414942),
    outline: const Color(0xFF717971),
    outlineVariant: const Color(0xFFC1C9C0),
    error: const Color(0xFFBA1A1A),
  );

  static final ColorScheme _darkScheme = ColorScheme.fromSeed(
    seedColor: primarySeed,
    brightness: Brightness.dark,
    primary: const Color(0xFF88D6A7),
    onPrimary: const Color(0xFF00391E),
    primaryContainer: const Color(0xFF00522E),
    onPrimaryContainer: const Color(0xFFB8F1CC),
    secondary: const Color(0xFFFFB4AB),
    onSecondary: const Color(0xFF690005),
    secondaryContainer: const Color(0xFF93000A),
    onSecondaryContainer: const Color(0xFFFFDAD6),
    surface: const Color(0xFF101512),
    surfaceContainerLow: const Color(0xFF161D19),
    surfaceContainer: const Color(0xFF1C2420),
    surfaceContainerHigh: const Color(0xFF252E29),
    onSurface: const Color(0xFFE2E3DE),
    onSurfaceVariant: const Color(0xFFC1C9C0),
    outline: const Color(0xFF8B938B),
    outlineVariant: const Color(0xFF414942),
    error: const Color(0xFFFFB4AB),
  );

  /// Escala de DV 3.1 sobre la fuente del sistema. Los roles que muestran
  /// puntuaciones, contadores, códigos o desgloses llevan figuras tabulares.
  static TextTheme _textTheme(TextTheme base) {
    TextStyle? style(
      TextStyle? from,
      double size,
      FontWeight weight, {
      bool tabular = false,
    }) {
      return from?.copyWith(
        fontSize: size,
        fontWeight: weight,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );
    }

    return base.copyWith(
      displaySmall: style(
        base.displaySmall,
        36,
        FontWeight.w700,
        tabular: true,
      ),
      headlineMedium: style(
        base.headlineMedium,
        28,
        FontWeight.w600,
        tabular: true,
      ),
      headlineSmall: style(base.headlineSmall, 24, FontWeight.w600),
      titleLarge: style(base.titleLarge, 20, FontWeight.w600),
      titleMedium: style(base.titleMedium, 16, FontWeight.w600, tabular: true),
      titleSmall: style(base.titleSmall, 14, FontWeight.w500),
      bodyLarge: style(base.bodyLarge, 16, FontWeight.w400),
      bodyMedium: style(base.bodyMedium, 14, FontWeight.w400, tabular: true),
      labelLarge: style(base.labelLarge, 14, FontWeight.w600),
      labelMedium: style(base.labelMedium, 12, FontWeight.w500, tabular: true),
      labelSmall: style(base.labelSmall, 11, FontWeight.w500, tabular: true),
    );
  }
}
