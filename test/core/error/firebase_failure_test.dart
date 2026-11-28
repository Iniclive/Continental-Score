import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/core/error/firebase_failure.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

FirebaseException _exception(String code) =>
    FirebaseException(plugin: 'test', code: code);

void main() {
  group('failureFromFirebase', () {
    test('network problems become NetworkFailure', () {
      for (final code in [
        'network-request-failed',
        'unavailable',
        'deadline-exceeded',
      ]) {
        expect(failureFromFirebase(_exception(code)), isA<NetworkFailure>());
      }
    });

    test('permission-denied becomes PermissionDeniedFailure', () {
      expect(
        failureFromFirebase(_exception('permission-denied')),
        isA<PermissionDeniedFailure>(),
      );
    });

    test('any other code becomes UnknownFailure', () {
      expect(
        failureFromFirebase(_exception('internal')),
        isA<UnknownFailure>(),
      );
    });
  });
}
