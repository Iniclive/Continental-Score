import 'package:continental_score/app.dart';
import 'package:continental_score/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Prueba de humo: la app arranca sin Firebase y muestra el título (DV 6).
  testWidgets('app starts and shows appTitle', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    final l10n = lookupAppLocalizations(const Locale('es'));
    expect(find.text(l10n.appTitle), findsOneWidget);
  });
}
