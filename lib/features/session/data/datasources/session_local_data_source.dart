import 'package:continental_score/features/session/domain/entities/active_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda en el dispositivo la partida activa, para volver a ella al reabrir
/// la app (DF 5.10, DT 4.2).
class SessionLocalDataSource {
  SessionLocalDataSource(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _gameIdKey = 'session.activeGame.gameId';
  static const _slotKey = 'session.activeGame.slot';

  /// La partida guardada, o nula si no hay o si quedó a medias.
  Future<ActiveGame?> loadActiveGame() async {
    final gameId = await _preferences.getString(_gameIdKey);
    final slot = await _preferences.getInt(_slotKey);
    if (gameId == null || slot == null) return null;
    return ActiveGame(gameId: gameId, slot: slot);
  }

  Future<void> saveActiveGame(ActiveGame activeGame) async {
    await _preferences.setString(_gameIdKey, activeGame.gameId);
    await _preferences.setInt(_slotKey, activeGame.slot);
  }

  Future<void> clearActiveGame() async {
    await _preferences.remove(_gameIdKey);
    await _preferences.remove(_slotKey);
  }
}
