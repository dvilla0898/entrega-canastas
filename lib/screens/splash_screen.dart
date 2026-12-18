import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';
import 'cabecera_screen.dart';
import 'home_shell.dart';

/// Pantalla de inicio con el logo mientras se abre la base local.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duracionMinima = const Duration(milliseconds: 1200),
  });

  final Duration duracionMinima;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    final state = context.read<AppState>();
    await Future.wait([
      state.cargar(),
      Future<void>.delayed(widget.duracionMinima),
    ]);
    if (!mounted) return;
    final listo = state.tieneCabecera && state.descarga != null;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) =>
            listo ? const HomeShell() : const CabeceraScreen(),
        transitionsBuilder: (_, animacion, _, child) =>
            FadeTransition(opacity: animacion, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogoCanasta(size: 110),
            SizedBox(height: 8),
            Text(
              'canastas',
              style: TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
                color: AppColors.texto,
              ),
            ),
            Text(
              'Entrega navideña',
              style: TextStyle(fontSize: 16, color: AppColors.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}
