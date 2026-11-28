import 'package:continental_score/core/router/app_router.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Raíz de la app: tema, router y localización (DT 4).
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Tema Material 3 básico; el definitivo (DV 2-3) es la primera tarea de la fase 1.
      theme: ThemeData(),
      // Delegados de material_ui (Flutter, Material y Cupertino): los de
      // flutter_localizations son del Material del framework.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
