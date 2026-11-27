import 'package:continental_score/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla de inicio (DF 5.1). De momento solo muestra el título; la maqueta
/// completa de DV 5.2 llega con su tarea.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          AppLocalizations.of(context).appTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
