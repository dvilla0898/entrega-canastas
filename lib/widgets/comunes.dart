import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Tarjeta blanca con borde suave y esquinas muy redondeadas.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = AppColors.tarjeta,
    this.borderColor = AppColors.borde,
    this.borderWidth = 1.5,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Título de sección con acción opcional a la derecha.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.titulo,
    this.accion,
    this.onAccion,
  });

  final String titulo;
  final String? accion;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          if (accion != null)
            TextButton(onPressed: onAccion, child: Text(accion!)),
        ],
      ),
    );
  }
}

/// Medidor en arco: la parte verde es el avance [valor] (0 a 1).
class ArcGauge extends StatelessWidget {
  const ArcGauge({
    super.key,
    required this.valor,
    required this.child,
    this.size = 170,
  });

  final double valor;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: valor.clamp(0, 1)),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          painter: _ArcPainter(v),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.valor);

  final double valor;

  static const _inicio = math.pi * 0.75;
  static const _barrido = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    const grosor = 12.0;
    final rect = Rect.fromLTWH(
      grosor / 2,
      grosor / 2,
      size.width - grosor,
      size.height - grosor,
    );
    final pista = Paint()
      ..color = AppColors.pista
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _inicio, _barrido, false, pista);
    if (valor > 0) {
      final avance = Paint()
        ..color = AppColors.verde
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, _inicio, _barrido * valor, false, avance);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.valor != valor;
}

/// Barra de progreso fina con etiqueta arriba y conteo abajo.
class BarraMetrica extends StatelessWidget {
  const BarraMetrica({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.total,
  });

  final String etiqueta;
  final int valor;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fraccion = total == 0 ? 0.0 : valor / total;
    return Column(
      children: [
        Text(
          etiqueta,
          style: const TextStyle(fontSize: 15, color: AppColors.textoSuave),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraccion.clamp(0, 1),
            minHeight: 8,
            color: AppColors.verde,
            backgroundColor: AppColors.pista,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$valor / $total',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Número grande con etiqueta, como en el resumen.
class Cifra extends StatelessWidget {
  const Cifra({
    super.key,
    required this.valor,
    required this.etiqueta,
    this.grande = false,
  });

  final int valor;
  final String etiqueta;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$valor',
          style: TextStyle(
            fontSize: grande ? 40 : 24,
            fontWeight: FontWeight.w900,
            letterSpacing: grande ? -1 : 0,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            etiqueta,
            maxLines: 1,
            style: TextStyle(
              fontSize: grande ? 16 : 14,
              color: AppColors.textoSuave,
            ),
          ),
        ),
      ],
    );
  }
}

/// Círculo con icono, usado en las filas de acciones y en los resultados.
class IconoCirculo extends StatelessWidget {
  const IconoCirculo({
    super.key,
    required this.icono,
    this.color = AppColors.verdeOscuro,
    this.fondo = AppColors.pista,
    this.size = 60,
  });

  final IconData icono;
  final Color color;
  final Color fondo;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
      child: Icon(icono, color: color, size: size * 0.46),
    );
  }
}

/// Logo de la app: canasta en un círculo menta con destellos.
class LogoCanasta extends StatelessWidget {
  const LogoCanasta({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.3,
      height: size * 1.2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7DE8D0), Color(0xFF1DB37E)],
              ),
            ),
            child: Icon(
              Icons.shopping_basket_rounded,
              color: Colors.white,
              size: size * 0.55,
            ),
          ),
          Positioned(
            top: 0,
            right: size * 0.05,
            child: Icon(
              Icons.auto_awesome,
              color: const Color(0xFFF5C842),
              size: size * 0.26,
            ),
          ),
          Positioned(
            bottom: size * 0.12,
            left: 0,
            child: Icon(
              Icons.auto_awesome,
              color: const Color(0xFFF5C842),
              size: size * 0.16,
            ),
          ),
        ],
      ),
    );
  }
}

/// Insignia pequeña de estado (sincronizado, pendiente).
class Insignia extends StatelessWidget {
  const Insignia({
    super.key,
    required this.texto,
    required this.color,
    required this.fondo,
    this.icono,
  });

  final String texto;
  final Color color;
  final Color fondo;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
