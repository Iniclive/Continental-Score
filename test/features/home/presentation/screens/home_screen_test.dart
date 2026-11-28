import 'package:continental_score/core/router/routes.dart';
import 'package:continental_score/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/test_app.dart';

Widget _home() => testApp(
  const HomeScreen(),
  routes: [testRoute(Routes.create), testRoute(Routes.join)],
);

void main() {
  group('HomeScreen', () {
    testWidgets('shows the title, subtitle and both actions', (tester) async {
      await tester.pumpWidget(_home());
      await tester.pumpAndSettle();

      expect(find.text(l10n.appTitle), findsOneWidget);
      expect(find.text(l10n.homeSubtitle), findsOneWidget);
      expect(find.text(l10n.homeCreateGame), findsOneWidget);
      expect(find.text(l10n.homeJoinGame), findsOneWidget);
      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.qr_code_scanner), findsOneWidget);
    });

    testWidgets('create game goes to the setup flow', (tester) async {
      await tester.pumpWidget(_home());
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.homeCreateGame));
      await tester.pumpAndSettle();

      expect(find.text(Routes.create), findsOneWidget);
    });

    testWidgets('join game goes to the join screen', (tester) async {
      await tester.pumpWidget(_home());
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.homeJoinGame));
      await tester.pumpAndSettle();

      expect(find.text(Routes.join), findsOneWidget);
    });

    testWidgets('fits 360 dp with large text', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(_home());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Los botones siguen accesibles haciendo scroll.
      await tester.scrollUntilVisible(
        find.text(l10n.homeJoinGame),
        100,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text(l10n.homeJoinGame), findsOneWidget);
    });
  });
}
