import 'package:continental_score/core/theme/app_sizes.dart';
import 'package:continental_score/shared/widgets/primary_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('shows its label and icon and reacts to taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          PrimaryButton(label: 'go', icon: Icons.add, onPressed: () => taps++),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.add), findsOneWidget);
      await tester.tap(find.text('go'));
      expect(taps, 1);
    });

    testWidgets('spans the width with the primary height', (tester) async {
      await tester.pumpWidget(
        testApp(PrimaryButton(label: 'go', onPressed: () {})),
      );
      await tester.pumpAndSettle();

      final size = tester.getSize(find.byType(FilledButton));
      expect(size.height, greaterThanOrEqualTo(AppSizes.primaryButtonHeight));
      expect(
        size.width,
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
      );
    });

    testWidgets('is disabled without a callback', (tester) async {
      await tester.pumpWidget(
        testApp(const PrimaryButton(label: 'go', onPressed: null)),
      );
      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.enabled, isFalse);
    });
  });
}
