import 'package:continental_score/features/session/data/providers/session_data_providers.dart';
import 'package:continental_score/features/session/domain/entities/session.dart';
import 'package:continental_score/features/session/domain/usecases/start_session_use_case.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_providers.g.dart';

@Riverpod(keepAlive: true)
StartSessionUseCase startSessionUseCase(Ref ref) =>
    StartSessionUseCase(ref.watch(sessionRepositoryProvider));

/// Sesión del dispositivo. Se lanza al arrancar sin bloquear la app
/// (`bootstrap`); las pantallas que necesitan el uid esperan a este provider.
/// Si falla (por ejemplo, la primera vez sin red), Riverpod la reintenta solo
/// varias veces con espera creciente, y mientras tanto sigue en carga. Agotados
/// los reintentos, se puede volver a lanzar con `ref.invalidate(sessionProvider)`.
@Riverpod(keepAlive: true)
Future<Session> session(Ref ref) => ref.watch(startSessionUseCaseProvider)();
