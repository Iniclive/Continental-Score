import 'package:continental_score/core/router/routes.dart';
import 'package:continental_score/core/theme/app_spacing.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:continental_score/shared/widgets/primary_button.dart';
import 'package:continental_score/shared/widgets/secondary_button.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla de inicio con las dos acciones de entrada (DF 5.1, DV 5.2).
///
/// Los palos de la cabecera llegan en la fase 7, Publicación (DV 5.2).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: _FillHeightScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _HomeHeader()),
              SizedBox(height: AppSpacing.lg),
              _HomeActions(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ocupa al menos el alto disponible, para que [child] pueda empujar sus
/// últimos elementos abajo, y hace scroll si no cabe (texto grande o
/// pantallas bajas).
class _FillHeightScrollView extends StatelessWidget {
  const _FillHeightScrollView({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - AppSpacing.md * 2,
          ),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}

/// Nombre de la app y subtítulo, centrados.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.appTitle,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.homeSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Crear partida (primaria) y unirse (secundaria), según DV 4.1.
class _HomeActions extends StatelessWidget {
  const _HomeActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          label: l10n.homeCreateGame,
          icon: Icons.add_circle_outline,
          onPressed: () => context.push(Routes.create),
        ),
        const SizedBox(height: AppSpacing.md),
        SecondaryButton(
          label: l10n.homeJoinGame,
          icon: Icons.qr_code_scanner,
          onPressed: () => context.push(Routes.join),
        ),
      ],
    );
  }
}
