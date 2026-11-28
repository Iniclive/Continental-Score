import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/features/session/data/datasources/auth_data_source.dart';
import 'package:continental_score/features/session/data/datasources/session_local_data_source.dart';
import 'package:continental_score/features/session/data/repositories/session_repository_impl.dart';
import 'package:continental_score/features/session/domain/entities/active_game.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthDataSource extends Mock implements AuthDataSource {}

class _MockSessionLocalDataSource extends Mock
    implements SessionLocalDataSource {}

void main() {
  const game = ActiveGame(gameId: 'ABC234', slot: 2);

  late _MockAuthDataSource auth;
  late _MockSessionLocalDataSource local;
  late SessionRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(game));

  setUp(() {
    auth = _MockAuthDataSource();
    local = _MockSessionLocalDataSource();
    repository = SessionRepositoryImpl(auth, local);
  });

  group('SessionRepositoryImpl.signIn', () {
    test('returns the uid', () async {
      when(() => auth.signInAnonymously()).thenAnswer((_) async => 'uid1');

      expect(await repository.signIn(), 'uid1');
    });

    test('turns a network error into NetworkFailure', () {
      when(() => auth.signInAnonymously())
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      expect(repository.signIn(), throwsA(isA<NetworkFailure>()));
    });

    test('turns any other Firebase error into UnknownFailure', () {
      when(() => auth.signInAnonymously())
          .thenThrow(FirebaseAuthException(code: 'operation-not-allowed'));

      expect(repository.signIn(), throwsA(isA<UnknownFailure>()));
    });
  });

  group('SessionRepositoryImpl active game', () {
    test('loads, saves and clears through the local source', () async {
      when(() => local.loadActiveGame()).thenAnswer((_) async => game);
      when(() => local.saveActiveGame(any())).thenAnswer((_) async {});
      when(() => local.clearActiveGame()).thenAnswer((_) async {});

      expect(await repository.loadActiveGame(), game);
      await repository.saveActiveGame(game);
      await repository.clearActiveGame();

      verify(() => local.saveActiveGame(game)).called(1);
      verify(() => local.clearActiveGame()).called(1);
    });

    test('turns storage errors into UnknownFailure', () {
      when(() => local.loadActiveGame()).thenThrow(Exception('storage'));
      when(() => local.saveActiveGame(any())).thenThrow(Exception('storage'));
      when(() => local.clearActiveGame()).thenThrow(Exception('storage'));

      expect(repository.loadActiveGame(), throwsA(isA<UnknownFailure>()));
      expect(repository.saveActiveGame(game), throwsA(isA<UnknownFailure>()));
      expect(repository.clearActiveGame(), throwsA(isA<UnknownFailure>()));
    });
  });
}
