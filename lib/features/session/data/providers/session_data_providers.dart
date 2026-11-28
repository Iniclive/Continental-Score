import 'package:continental_score/core/firebase/firebase_providers.dart';
import 'package:continental_score/features/session/data/datasources/auth_data_source.dart';
import 'package:continental_score/features/session/data/datasources/session_local_data_source.dart';
import 'package:continental_score/features/session/data/repositories/session_repository_impl.dart';
import 'package:continental_score/features/session/domain/repositories/session_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'session_data_providers.g.dart';

/// Cableado de datos de `session` (DT 3.2). La sesión es global, así que todo
/// es `keepAlive` (DT 5.2).
@Riverpod(keepAlive: true)
SharedPreferencesAsync sharedPreferences(Ref ref) => SharedPreferencesAsync();

@Riverpod(keepAlive: true)
SessionRepository sessionRepository(Ref ref) => SessionRepositoryImpl(
  AuthDataSource(ref.watch(firebaseAuthProvider)),
  SessionLocalDataSource(ref.watch(sharedPreferencesProvider)),
);
