import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Paleta de la app: fondo claro, tarjetas blancas, acento verde y botones
/// principales casi negros.
class AppColors {
  AppColors._();

  static const fondo = Color(0xFFF6F7F9);
  static const tarjeta = Colors.white;
  static const borde = Color(0xFFE4E7EB);
  static const pista = Color(0xFFE9EBEE);
  static const texto = Color(0xFF15171A);
  static const textoSuave = Color(0xFF5F646B);
  static const verde = Color(0xFF1DB37E);
  static const verdeOscuro = Color(0xFF17694A);
  static const menta = Color(0xFFEAFBF5);
  static const mentaBorde = Color(0xFF52A982);
  static const negro = Color(0xFF1F2224);
  static const ambar = Color(0xFFB86E00);
  static const ambarFondo = Color(0xFFFFF4E0);
  static const rojo = Color(0xFFC62E2E);
  static const rojoFondo = Color(0xFFFDECEC);
}

final formatoFechaHora = DateFormat('dd/MM/yyyy HH:mm:ss');
final formatoFechaHoraCorta = DateFormat('dd/MM/yyyy HH:mm');
final formatoHora = DateFormat('HH:mm');

ThemeData construirTema() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.verde,
      primary: AppColors.verdeOscuro,
      surface: AppColors.fondo,
    ),
    scaffoldBackgroundColor: AppColors.fondo,
  );

  final textos = base.textTheme.apply(
    bodyColor: AppColors.texto,
    displayColor: AppColors.texto,
  );

  return base.copyWith(
    textTheme: textos.copyWith(
      displaySmall: textos.displaySmall?.copyWith(
        fontWeight: FontWeight.w900,
        fontSize: 40,
        letterSpacing: -1,
        height: 1.05,
      ),
      headlineSmall: textos.headlineSmall?.copyWith(
        fontWeight: FontWeight.w900,
        fontSize: 24,
        letterSpacing: -0.4,
      ),
      titleMedium: textos.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 18,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.fondo,
      foregroundColor: AppColors.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.negro,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.pista,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.texto,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.borde, width: 1.5),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.verdeOscuro,
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.borde, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.borde, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.mentaBorde, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: states.contains(WidgetState.selected)
              ? AppColors.verde
              : AppColors.textoSuave,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 28,
          color: states.contains(WidgetState.selected)
              ? AppColors.verde
              : AppColors.textoSuave,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.negro,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
  );
}
