import 'package:continental_score/features/session/data/datasources/auth_data_source.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockUserCredential extends Mock implements UserCredential {}

void main() {
  late _MockFirebaseAuth auth;
  late AuthDataSource source;

  setUp(() {
    auth = _MockFirebaseAuth();
    source = AuthDataSource(auth);
  });

  User user(String uid) {
    final user = _MockUser();
    when(() => user.uid).thenReturn(uid);
    return user;
  }

  group('AuthDataSource.signInAnonymously', () {
    test('reuses the current user without signing in again', () async {
      final current = user('existing');
      when(() => auth.currentUser).thenReturn(current);

      expect(await source.signInAnonymously(), 'existing');
      verifyNever(() => auth.signInAnonymously());
    });

    test('creates an anonymous user when there is none', () async {
      final credential = _MockUserCredential();
      final created = user('new');
      when(() => auth.currentUser).thenReturn(null);
      when(() => credential.user).thenReturn(created);
      when(() => auth.signInAnonymously()).thenAnswer((_) async => credential);

      expect(await source.signInAnonymously(), 'new');
      verify(() => auth.signInAnonymously()).called(1);
    });

    test('fails if Firebase returns no user', () async {
      final credential = _MockUserCredential();
      when(() => auth.currentUser).thenReturn(null);
      when(() => credential.user).thenReturn(null);
      when(() => auth.signInAnonymously()).thenAnswer((_) async => credential);

      expect(source.signInAnonymously(), throwsA(isA<FirebaseAuthException>()));
    });
  });
}
