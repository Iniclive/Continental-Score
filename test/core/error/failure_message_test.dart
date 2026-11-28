import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/core/error/failure_message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  group('failureMessage', () {
    final expected = <Failure, String>{
      const GameNotFound(): l10n.joinErrorNotFound,
      const GameFull(): l10n.joinErrorFull,
      const GameAlreadyStarted(): l10n.commonErrorGameAlreadyStarted,
      const NameTaken(): l10n.joinErrorNameTaken,
      const PermissionDeniedFailure(): l10n.commonErrorPermissionDenied,
      const NetworkFailure(): l10n.joinErrorOffline,
      const UnknownFailure(): l10n.commonErrorUnknown,
    };

    for (final MapEntry(key: failure, value: text) in expected.entries) {
      test('${failure.runtimeType} uses its own text', () {
        expect(failureMessage(failure, l10n), text);
      });
    }

    test('every failure has a different text', () {
      final texts = expected.keys.map((f) => failureMessage(f, l10n)).toSet();
      expect(texts, hasLength(expected.length));
    });

    test('any other error uses the unknown text', () {
      expect(failureMessage(StateError('boom'), l10n), l10n.commonErrorUnknown);
    });
  });
}
