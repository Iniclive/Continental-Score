import 'package:continental_score/core/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// Acción secundaria a todo el ancho (DV 4.1): `OutlinedButton` de 48 dp de
/// alto como mínimo, para alternativas directas a la acción primaria.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;

  /// Si es nulo, el botón aparece desactivado.
  final VoidCallback? onPressed;

  final IconData? icon;

  static final ButtonStyle _style = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
  );

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    // Sin icono, `OutlinedButton.icon` se comporta como un `OutlinedButton`.
    return OutlinedButton.icon(
      style: _style,
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon),
      label: Text(label),
    );
  }
}
