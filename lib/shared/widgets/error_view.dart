import 'package:continental_score/core/error/failure_message.dart';
import 'package:continental_score/core/router/routes.dart';
import 'package:continental_score/core/theme/app_spacing.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Estado de error: icono, mensaje traducido y una acción (DV 4.2).
///
/// Con [onRetry] ofrece *Reintentar*; sin él, *Volver al inicio*.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  /// Error que se muestra; si no es un `Failure`, se trata como desconocido.
  final Object error;

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              failureMessage(error, l10n),
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onRetry ?? () => context.go(Routes.home),
              child: Text(
                onRetry == null ? l10n.commonBackHome : l10n.commonRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
