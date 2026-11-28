import 'package:continental_score/app.dart';
import 'package:continental_score/core/router/routes.dart';
import 'package:continental_score/core/theme/app_theme.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Textos en español para comparar en los tests.
final l10n = lookupAppLocalizations(const Locale('es'));

/// Texto de la ruta de inicio de [testApp], para comprobar que se ha vuelto.
const testHomeText = 'home';

/// Ruta de prueba que solo muestra su propia ruta, para comprobar a dónde se
/// ha navegado.
GoRoute testRoute(String path) => GoRoute(
  path: path,
  builder: (_, _) => Scaffold(body: Text(path)),
);

/// Monta [child] como lo hace la app (tema, delegados y locale) dentro de un
/// router con la ruta de inicio, para que se pueda navegar a `Routes.home`.
/// [routes] añade destinos a los que [child] puede navegar.
Widget testApp(Widget child, {List<RouteBase> routes = const []}) {
  final router = GoRouter(
    initialLocation: '/test',
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const Scaffold(body: Text(testHomeText)),
      ),
      GoRoute(
        path: '/test',
        builder: (_, _) => Scaffold(body: child),
      ),
      ...routes,
    ],
  );
  return MaterialApp.router(
    theme: AppTheme.light,
    locale: const Locale('es'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );
}
