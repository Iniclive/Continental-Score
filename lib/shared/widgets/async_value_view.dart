import 'package:continental_score/shared/widgets/empty_view.dart';
import 'package:continental_score/shared/widgets/error_view.dart';
import 'package:continental_score/shared/widgets/loading_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Cuándo cuentan los datos como vacíos y qué mensaje se muestra entonces.
typedef EmptyState<T> = ({bool Function(T data) isEmpty, String message});

/// Estados uniformes de carga, error, vacío y datos para las pantallas
/// conectadas (DV 4.2, DT 6.4).
///
/// Cuando ya hay datos, una recarga no vuelve a mostrar la carga completa:
/// los valores se actualizan en su sitio.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.loadingMessage,
    this.onRetry,
    this.empty,
  });

  final AsyncValue<T> value;

  /// Construye la pantalla con los datos.
  final Widget Function(T data) data;

  /// Texto del estado de carga. Si es nulo, se usa el genérico.
  final String? loadingMessage;

  /// Acción de *Reintentar* del estado de error. Si es nula, el error ofrece
  /// *Volver al inicio*.
  final VoidCallback? onRetry;

  /// Estado vacío. Si es nulo, los datos se muestran siempre.
  final EmptyState<T>? empty;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnReload: true,
      loading: () => LoadingView(message: loadingMessage),
      error: (error, _) => ErrorView(error: error, onRetry: onRetry),
      data: (value) => switch (empty) {
        (:final isEmpty, :final message) when isEmpty(value) => EmptyView(
          message: message,
        ),
        _ => data(value),
      },
    );
  }
}
