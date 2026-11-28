import 'package:continental_score/core/theme/app_sizes.dart';
import 'package:continental_score/shared/widgets/secondary_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  group('SecondaryButton', () {
    testWidgets('shows its label and icon and reacts to taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          SecondaryButton(
            label: 'join',
            icon: Icons.qr_code_scanner,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.qr_code_scanner), findsOneWidget);
      await tester.tap(find.text('join'));
      expect(taps, 1);
    });

    testWidgets('spans the width with the minimum height', (tester) async {
      await tester.pumpWidget(
        testApp(SecondaryButton(label: 'join', onPressed: () {})),
      );
      await tester.pumpAndSettle();

      final size = tester.getSize(find.byType(OutlinedButton));
      expect(size.height, greaterThanOrEqualTo(AppSizes.minTouchTarget));
      expect(
        size.width,
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
      );
    });

    testWidgets('is disabled without a callback', (tester) async {
      await tester.pumpWidget(
        testApp(const SecondaryButton(label: 'join', onPressed: null)),
      );
      await tester.pumpAndSettle();

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
      expect(button.enabled, isFalse);
    });
  });
}
