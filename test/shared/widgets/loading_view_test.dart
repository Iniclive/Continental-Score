import 'package:continental_score/shared/widgets/loading_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  group('LoadingView', () {
    testWidgets('shows the generic text by default', (tester) async {
      await tester.pumpWidget(testApp(const LoadingView()));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(l10n.commonLoading), findsOneWidget);
    });

    testWidgets('shows the given text', (tester) async {
      await tester.pumpWidget(testApp(const LoadingView(message: 'custom')));
      await tester.pump();

      expect(find.text('custom'), findsOneWidget);
      expect(find.text(l10n.commonLoading), findsNothing);
    });
  });
}
