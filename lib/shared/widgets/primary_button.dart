import 'package:continental_score/core/theme/app_radius.dart';
import 'package:continental_score/core/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// Acción primaria de la pantalla (DV 4.1): `FilledButton` a todo el ancho,
/// de 52 dp de alto y con radio `AppRadius.lg`. Como mucho una por pantalla.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;

  /// Si es nulo, el botón aparece desactivado.
  final VoidCallback? onPressed;

  final IconData? icon;

  static final ButtonStyle _style = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    // Sin icono, `FilledButton.icon` se comporta como un `FilledButton` normal.
    return FilledButton.icon(
      style: _style,
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon),
      label: Text(label),
    );
  }
}
