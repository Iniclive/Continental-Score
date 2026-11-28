import 'package:continental_score/core/router/app_router.dart';
import 'package:continental_score/core/theme/app_theme.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Delegados de localización de la app, compartidos con los tests.
///
/// Son los de material_ui (Flutter, Material y Cupertino): los de
/// flutter_localizations, que usa `AppLocalizations.localizationsDelegates`,
/// son del Material del framework.
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Raíz de la app: tema, router y localización (DT 4).
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Sin `themeMode`: su valor por defecto, ThemeMode.system, es el que pide
      // DV 2.2 (sigue al sistema, sin selector).
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
