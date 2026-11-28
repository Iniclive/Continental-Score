import 'package:continental_score/shared/widgets/empty_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  group('EmptyView', () {
    testWidgets('shows its message', (tester) async {
      await tester.pumpWidget(testApp(const EmptyView(message: 'empty')));
      await tester.pumpAndSettle();

      expect(find.text('empty'), findsOneWidget);
    });
  });
}
