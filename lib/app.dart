import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Raíz de la app.
class EntregaCanastasApp extends StatelessWidget {
  const EntregaCanastasApp({
    super.key,
    required this.state,
    this.duracionSplash = const Duration(milliseconds: 1200),
  });

  final AppState state;
  final Duration duracionSplash;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        title: 'Entrega de canastas',
        debugShowCheckedModeBanner: false,
        theme: construirTema(),
        home: SplashScreen(duracionMinima: duracionSplash),
      ),
    );
  }
}
