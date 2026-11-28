import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/features/session/data/providers/session_data_providers.dart';
import 'package:continental_score/features/session/domain/entities/session.dart';
import 'package:continental_score/features/session/domain/repositories/session_repository.dart';
import 'package:continental_score/features/session/presentation/providers/session_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  late _MockSessionRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _MockSessionRepository();
    container = ProviderContainer(
      overrides: [sessionRepositoryProvider.overrideWithValue(repository)],
      // Sin los reintentos automáticos de Riverpod, para que el fallo se vea
      // enseguida en vez de quedarse en carga.
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
  });

  group('sessionProvider', () {
    test('starts the session with the repository', () async {
      when(() => repository.signIn()).thenAnswer((_) async => 'uid1');
      when(() => repository.loadActiveGame()).thenAnswer((_) async => null);

      expect(
        await container.read(sessionProvider.future),
        const Session(uid: 'uid1'),
      );
    });

    test('can be retried after a failure', () async {
      when(() => repository.signIn()).thenThrow(const NetworkFailure());
      await expectLater(
        container.read(sessionProvider.future),
        throwsA(isA<NetworkFailure>()),
      );

      when(() => repository.signIn()).thenAnswer((_) async => 'uid1');
      when(() => repository.loadActiveGame()).thenAnswer((_) async => null);
      container.invalidate(sessionProvider);

      expect(
        await container.read(sessionProvider.future),
        const Session(uid: 'uid1'),
      );
    });
  });
}
