import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/core/error/firebase_failure.dart';
import 'package:continental_score/features/session/data/datasources/auth_data_source.dart';
import 'package:continental_score/features/session/data/datasources/session_local_data_source.dart';
import 'package:continental_score/features/session/domain/entities/active_game.dart';
import 'package:continental_score/features/session/domain/repositories/session_repository.dart';
import 'package:firebase_core/firebase_core.dart';

/// [SessionRepository] sobre Firebase Auth y `shared_preferences`. Los
/// errores de Firebase salen como `Failure` (DT 8.3).
class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._auth, this._local);

  final AuthDataSource _auth;
  final SessionLocalDataSource _local;

  @override
  Future<String> signIn() async {
    try {
      return await _auth.signInAnonymously();
    } on FirebaseException catch (exception) {
      throw failureFromFirebase(exception);
    }
  }

  @override
  Future<ActiveGame?> loadActiveGame() => _guardLocal(_local.loadActiveGame);

  @override
  Future<void> saveActiveGame(ActiveGame activeGame) =>
      _guardLocal(() => _local.saveActiveGame(activeGame));

  @override
  Future<void> clearActiveGame() => _guardLocal(_local.clearActiveGame);

  /// Los fallos del almacenamiento del dispositivo (por ejemplo, una
  /// `PlatformException`) también salen como `Failure`.
  Future<T> _guardLocal<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception {
      throw const UnknownFailure();
    }
  }
}
