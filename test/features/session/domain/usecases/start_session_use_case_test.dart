import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/features/session/domain/entities/active_game.dart';
import 'package:continental_score/features/session/domain/entities/session.dart';
import 'package:continental_score/features/session/domain/repositories/session_repository.dart';
import 'package:continental_score/features/session/domain/usecases/start_session_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  late _MockSessionRepository repository;
  late StartSessionUseCase startSession;

  setUp(() {
    repository = _MockSessionRepository();
    startSession = StartSessionUseCase(repository);
  });

  group('StartSessionUseCase', () {
    test('returns the uid and the saved active game', () async {
      const game = ActiveGame(gameId: 'ABC234', slot: 2);
      when(() => repository.signIn()).thenAnswer((_) async => 'uid1');
      when(() => repository.loadActiveGame()).thenAnswer((_) async => game);

      expect(
        await startSession(),
        const Session(uid: 'uid1', activeGame: game),
      );
    });

    test('works without an active game', () async {
      when(() => repository.signIn()).thenAnswer((_) async => 'uid1');
      when(() => repository.loadActiveGame()).thenAnswer((_) async => null);

      expect(await startSession(), const Session(uid: 'uid1'));
    });

    test('propagates the failure when signing in fails', () {
      when(() => repository.signIn()).thenThrow(const NetworkFailure());

      expect(startSession(), throwsA(isA<NetworkFailure>()));
      verifyNever(() => repository.loadActiveGame());
    });
  });
}
