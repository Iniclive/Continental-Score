import 'dart:async';

import 'package:continental_score/core/error/failure.dart';
import 'package:continental_score/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

AsyncValueView<List<String>> _view(
  AsyncValue<List<String>> value, {
  VoidCallback? onRetry,
}) {
  return AsyncValueView<List<String>>(
    value: value,
    onRetry: onRetry,
    empty: (isEmpty: (items) => items.isEmpty, message: 'empty'),
    data: (items) => Text(items.join(',')),
  );
}

// Providers para probar una recarga real: al cambiar `_source`, `_items`
// se vuelve a calcular y pasa a cargando conservando el valor anterior.
class _Source extends Notifier<int> {
  @override
  int build() => 1;

  void next() => state++;
}

final _source = NotifierProvider<_Source, int>(_Source.new);
final _completers = <Completer<int>>[];
final _items = FutureProvider<int>((ref) {
  ref.watch(_source);
  final completer = Completer<int>();
  _completers.add(completer);
  return completer.future;
});

void main() {
  group('AsyncValueView', () {
    testWidgets('shows loading with the given text', (tester) async {
      await tester.pumpWidget(
        testApp(
          AsyncValueView<int>(
            value: const AsyncLoading(),
            loadingMessage: 'loading game',
            data: (value) => Text('$value'),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('loading game'), findsOneWidget);
    });

    testWidgets('shows the data', (tester) async {
      await tester.pumpWidget(testApp(_view(const AsyncData(['a', 'b']))));
      await tester.pump();

      expect(find.text('a,b'), findsOneWidget);
    });

    testWidgets('shows the empty state', (tester) async {
      await tester.pumpWidget(testApp(_view(const AsyncData([]))));
      await tester.pump();

      expect(find.text('empty'), findsOneWidget);
    });

    testWidgets('shows the data when there is no empty state', (tester) async {
      await tester.pumpWidget(
        testApp(
          AsyncValueView<List<String>>(
            value: const AsyncData([]),
            data: (items) => Text('items ${items.length}'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('items 0'), findsOneWidget);
    });

    testWidgets('shows the failure text and retries', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        testApp(
          _view(
            const AsyncError(NetworkFailure(), StackTrace.empty),
            onRetry: () => retries++,
          ),
        ),
      );
      await tester.pump();

      expect(find.text(l10n.joinErrorOffline), findsOneWidget);
      await tester.tap(find.text(l10n.commonRetry));
      expect(retries, 1);
    });

    testWidgets('keeps the data while reloading', (tester) async {
      _completers.clear();
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: testApp(
            Consumer(
              builder: (context, ref, _) => AsyncValueView<int>(
                value: ref.watch(_items),
                data: (value) => Text('value $value'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      _completers.last.complete(1);
      await tester.pump();
      expect(find.text('value 1'), findsOneWidget);

      // Recarga: el provider vuelve a cargar, pero la vista conserva el dato.
      container.read(_source.notifier).next();
      await tester.pump();
      expect(container.read(_items).isReloading, isTrue);
      expect(find.text('value 1'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      _completers.last.complete(2);
      await tester.pumpAndSettle();
      expect(find.text('value 2'), findsOneWidget);
    });

    testWidgets('fits 360 dp with large text', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      for (final value in <AsyncValue<List<String>>>[
        const AsyncLoading(),
        const AsyncError(UnknownFailure(), StackTrace.empty),
        const AsyncData([]),
      ]) {
        await tester.pumpWidget(testApp(_view(value, onRetry: () {})));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
