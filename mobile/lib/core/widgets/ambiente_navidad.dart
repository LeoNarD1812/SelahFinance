import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Lienzo aireado con brillos pastel suaves (durazno + azul hielo) detrás del contenido.
class FondoPastelAmbiental extends StatelessWidget {
  const FondoPastelAmbiental({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.fondo),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _BrillosPastelPainter()),
            ),
          ),
          Theme(
            data: tema.copyWith(scaffoldBackgroundColor: Colors.transparent),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _BrillosPastelPainter extends CustomPainter {
  const _BrillosPastelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void pintarHalo(Offset centro, double radio, Color color) {
      final rect = Rect.fromCircle(center: centro, radius: radio);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(rect);
      canvas.drawCircle(centro, radio, paint);
    }

    // Brillo cálido durazno arriba a la derecha
    pintarHalo(
      Offset(size.width * 0.90, size.height * 0.14),
      size.width * 0.78,
      AppColors.brilloDurazno.withValues(alpha: 0.75),
    );
    // Brillo azul hielo al centro-izquierda
    pintarHalo(
      Offset(size.width * 0.08, size.height * 0.50),
      size.width * 0.86,
      AppColors.brilloAzul.withValues(alpha: 0.82),
    );
    // Brillo suave durazno abajo a la derecha
    pintarHalo(
      Offset(size.width * 0.84, size.height * 0.84),
      size.width * 0.65,
      AppColors.brilloDurazno.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Capa sutil navideña con copos de nieve cayendo en bucle continuo sin bloquear toques.
class CoposNieveNavidad extends StatefulWidget {
  const CoposNieveNavidad({super.key});

  @override
  State<CoposNieveNavidad> createState() => _CoposNieveNavidadState();
}

class _CoposNieveNavidadState extends State<CoposNieveNavidad>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  static final List<_Copo> _copos = List.generate(26, (i) {
    final rnd = math.Random(20261225 + i * 97);
    return _Copo(
      x0: rnd.nextDouble(),
      y0: rnd.nextDouble(),
      ciclosVerticales: 1 + rnd.nextInt(3),
      amplitudX: 6 + rnd.nextDouble() * 14,
      ciclosSway: 1 + rnd.nextInt(2),
      fase: rnd.nextDouble() * math.pi * 2,
      radio: 2.2 + rnd.nextDouble() * 4.2,
      opacidad: 0.34 + rnd.nextDouble() * 0.36,
      esEstrella: i % 2 == 0,
      giroVueltas: (i.isEven ? 1 : -1) * (1 + rnd.nextInt(2)),
    );
  });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => CustomPaint(
            painter: _NievePainter(progreso: _controller.value, copos: _copos),
          ),
        ),
      ),
    );
  }
}

class _Copo {
  const _Copo({
    required this.x0,
    required this.y0,
    required this.ciclosVerticales,
    required this.amplitudX,
    required this.ciclosSway,
    required this.fase,
    required this.radio,
    required this.opacidad,
    required this.esEstrella,
    required this.giroVueltas,
  });

  final double x0;
  final double y0;
  final int ciclosVerticales;
  final double amplitudX;
  final int ciclosSway;
  final double fase;
  final double radio;
  final double opacidad;
  final bool esEstrella;
  final int giroVueltas;
}

class _NievePainter extends CustomPainter {
  const _NievePainter({required this.progreso, required this.copos});

  final double progreso;
  final List<_Copo> copos;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final margen = 16.0;
    final altoTotal = size.height + margen * 2;
    final paintBorde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.25;
    final paintCentro = Paint()..style = PaintingStyle.fill;

    for (final c in copos) {
      final fy = (c.y0 + progreso * c.ciclosVerticales) % 1.0;
      final y = fy * altoTotal - margen;
      final x = c.x0 * size.width +
          math.sin(2 * math.pi * c.ciclosSway * progreso + c.fase) * c.amplitudX;
      final pos = Offset(x, y);

      if (c.esEstrella) {
        final r = c.radio + 1.4;
        final angBase = 2 * math.pi * c.giroVueltas * progreso + c.fase;
        paintBorde.color = const Color(0xFF8AA8DB).withValues(alpha: c.opacidad * 0.85);
        for (var k = 0; k < 3; k++) {
          final a = angBase + k * (math.pi / 3);
          final dx = math.cos(a) * r;
          final dy = math.sin(a) * r;
          canvas.drawLine(pos - Offset(dx, dy), pos + Offset(dx, dy), paintBorde);
        }
        paintCentro.color = Colors.white.withValues(alpha: (c.opacidad + 0.2).clamp(0.0, 1.0));
        canvas.drawCircle(pos, 1.3, paintCentro);
      } else {
        paintCentro.color = const Color(0xFFA7C1EC).withValues(alpha: c.opacidad * 0.72);
        canvas.drawCircle(pos, c.radio, paintCentro);
        paintCentro.color = Colors.white.withValues(alpha: (c.opacidad + 0.15).clamp(0.0, 1.0));
        canvas.drawCircle(pos, c.radio * 0.62, paintCentro);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NievePainter oldDelegate) => oldDelegate.progreso != progreso;
}
