import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/shared/widgets/error_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  group('ErrorView', () {
    testWidgets('shows the failure text and retries', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        testApp(ErrorView(error: const GameFull(), onRetry: () => retries++)),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.joinErrorFull), findsOneWidget);
      expect(find.text(l10n.commonBackHome), findsNothing);

      await tester.tap(find.text(l10n.commonRetry));
      expect(retries, 1);
    });

    testWidgets('treats any other error as unknown', (tester) async {
      await tester.pumpWidget(testApp(ErrorView(error: StateError('boom'))));
      await tester.pumpAndSettle();

      expect(find.text(l10n.commonErrorUnknown), findsOneWidget);
    });

    testWidgets('goes home when it cannot retry', (tester) async {
      await tester.pumpWidget(
        testApp(const ErrorView(error: NetworkFailure())),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.commonRetry), findsNothing);
      await tester.tap(find.text(l10n.commonBackHome));
      await tester.pumpAndSettle();

      expect(find.text(testHomeText), findsOneWidget);
    });
  });
}
