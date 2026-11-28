import 'package:material_ui/material_ui.dart';

/// Colores de estados propios de Continental que no cubren los roles de
/// Material 3 (DV 2.3).
@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.leaderAccent,
    required this.cleanCloseBonus,
    required this.scannerGuideNeutral,
    required this.scannerGuideStable,
    required this.editedWarning,
    required this.pendingStatus,
    required this.submittedStatus,
  });

  static const GameColors light = GameColors(
    leaderAccent: Color(0xFFB8860B),
    cleanCloseBonus: Color(0xFF2E7D32),
    scannerGuideNeutral: Color(0xB3FFFFFF),
    scannerGuideStable: Color(0xFF00C853),
    editedWarning: Color(0xFFED6C02),
    pendingStatus: Color(0xFF717971),
    submittedStatus: Color(0xFF1B5E3A),
  );

  static const GameColors dark = GameColors(
    leaderAccent: Color(0xFFE5C158),
    cleanCloseBonus: Color(0xFF81C784),
    scannerGuideNeutral: Color(0xB3FFFFFF),
    scannerGuideStable: Color(0xFF00E676),
    editedWarning: Color(0xFFFFB74D),
    pendingStatus: Color(0xFF8B938B),
    submittedStatus: Color(0xFF88D6A7),
  );

  /// Icono o insignia del jugador en cabeza.
  final Color leaderAccent;

  /// Puntuación negativa por cerrar sin cartas.
  final Color cleanCloseBonus;

  /// Marco guía de la cámara mientras busca cartas.
  final Color scannerGuideNeutral;

  /// Marco guía de la cámara cuando la detección es estable.
  final Color scannerGuideStable;

  /// Lápiz y chip de puntuación editada.
  final Color editedWarning;

  /// Jugador pendiente de puntuar en la ronda.
  final Color pendingStatus;

  /// Jugador que ya ha apuntado en la ronda.
  final Color submittedStatus;

  @override
  GameColors copyWith({
    Color? leaderAccent,
    Color? cleanCloseBonus,
    Color? scannerGuideNeutral,
    Color? scannerGuideStable,
    Color? editedWarning,
    Color? pendingStatus,
    Color? submittedStatus,
  }) {
    return GameColors(
      leaderAccent: leaderAccent ?? this.leaderAccent,
      cleanCloseBonus: cleanCloseBonus ?? this.cleanCloseBonus,
      scannerGuideNeutral: scannerGuideNeutral ?? this.scannerGuideNeutral,
      scannerGuideStable: scannerGuideStable ?? this.scannerGuideStable,
      editedWarning: editedWarning ?? this.editedWarning,
      pendingStatus: pendingStatus ?? this.pendingStatus,
      submittedStatus: submittedStatus ?? this.submittedStatus,
    );
  }

  @override
  GameColors lerp(GameColors? other, double t) {
    if (other == null) return this;
    // Color.lerp solo devuelve null si los dos extremos lo son, y aquí nunca lo son.
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return GameColors(
      leaderAccent: mix(leaderAccent, other.leaderAccent),
      cleanCloseBonus: mix(cleanCloseBonus, other.cleanCloseBonus),
      scannerGuideNeutral: mix(scannerGuideNeutral, other.scannerGuideNeutral),
      scannerGuideStable: mix(scannerGuideStable, other.scannerGuideStable),
      editedWarning: mix(editedWarning, other.editedWarning),
      pendingStatus: mix(pendingStatus, other.pendingStatus),
      submittedStatus: mix(submittedStatus, other.submittedStatus),
    );
  }
}

/// Acceso a [GameColors] sin el operador `!`: `Theme.of(context).gameColors`.
///
/// Si el tema no registra la extensión, falla de forma explícita: es un tema
/// mal montado (por ejemplo, un `Theme` local creado sin partir de `AppTheme`).
extension GameColorsTheme on ThemeData {
  GameColors get gameColors =>
      extension<GameColors>() ??
      (throw StateError('El tema no registra GameColors (usa AppTheme).'));
}
