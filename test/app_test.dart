import 'package:continental_score/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  // Prueba de humo: la app arranca sin Firebase y muestra el título (DV 6).
  testWidgets('app starts and shows appTitle', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    expect(find.text(l10n.appTitle), findsOneWidget);
  });
}
