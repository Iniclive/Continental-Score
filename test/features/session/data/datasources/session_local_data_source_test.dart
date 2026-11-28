import 'package:continental_score/features/session/data/datasources/session_local_data_source.dart';
import 'package:continental_score/features/session/domain/entities/active_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `SharedPreferencesAsync` en memoria, con solo lo que usa la fuente local.
class _InMemoryPreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, Object>{};

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<int?> getInt(String key) async => values[key] as int?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> setInt(String key, int value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

void main() {
  late _InMemoryPreferences preferences;
  late SessionLocalDataSource source;

  setUp(() {
    preferences = _InMemoryPreferences();
    source = SessionLocalDataSource(preferences);
  });

  group('SessionLocalDataSource', () {
    test('has no active game at first', () async {
      expect(await source.loadActiveGame(), isNull);
    });

    test('loads the active game it saved', () async {
      const game = ActiveGame(gameId: 'ABC234', slot: 3);

      await source.saveActiveGame(game);

      expect(await source.loadActiveGame(), game);
    });

    test('a new save replaces the previous one', () async {
      await source.saveActiveGame(const ActiveGame(gameId: 'ABC234', slot: 3));
      await source.saveActiveGame(const ActiveGame(gameId: 'XYZ789', slot: 1));

      expect(
        await source.loadActiveGame(),
        const ActiveGame(gameId: 'XYZ789', slot: 1),
      );
    });

    test('clearing removes the active game', () async {
      await source.saveActiveGame(const ActiveGame(gameId: 'ABC234', slot: 3));

      await source.clearActiveGame();

      expect(await source.loadActiveGame(), isNull);
      expect(preferences.values, isEmpty);
    });

    test('ignores a half-saved game', () async {
      preferences.values['session.activeGame.gameId'] = 'ABC234';

      expect(await source.loadActiveGame(), isNull);
    });
  });
}
