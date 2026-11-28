import 'package:continental_score/core/theme/app_spacing.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Estado de carga: indicador centrado con un texto breve (DV 4.2).
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  /// Texto bajo el indicador, por ejemplo "Cargando partida...". Si es nulo,
  /// se usa el genérico.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              message ?? AppLocalizations.of(context).commonLoading,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
