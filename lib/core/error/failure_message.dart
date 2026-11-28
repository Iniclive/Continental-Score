import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/l10n/app_localizations.dart';

/// Texto para el usuario de cualquier error (DT 11.3). Lo que no es un
/// [Failure] se trata como [UnknownFailure].
///
/// Solo se usa desde la UI: depende de `AppLocalizations`, así que `domain` y
/// `data` no deben importarlo. El `switch` es exhaustivo: si se añade un fallo
/// nuevo, el compilador obliga a darle texto.
String failureMessage(Object error, AppLocalizations l10n) {
  final failure = error is Failure ? error : const UnknownFailure();
  return switch (failure) {
    GameNotFound() => l10n.joinErrorNotFound,
    GameFull() => l10n.joinErrorFull,
    GameAlreadyStarted() => l10n.commonErrorGameAlreadyStarted,
    NameTaken() => l10n.joinErrorNameTaken,
    PermissionDeniedFailure() => l10n.commonErrorPermissionDenied,
    NetworkFailure() => l10n.joinErrorOffline,
    UnknownFailure() => l10n.commonErrorUnknown,
  };
}
