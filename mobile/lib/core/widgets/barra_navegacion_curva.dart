import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Íconos vectoriales de trazo redondeado y relleno duotone al seleccionarse,
/// pensados para la barra de navegación curva.
enum TipoIconoNav {
  inicio,
  movimientos,
  diezmos,
  metas,
  reportes,
  resumen,
  usuarios,
  iglesias,
  integraciones,
}

class DestinoNavCurva {
  const DestinoNavCurva({
    required this.etiqueta,
    required this.icono,
  });

  final String etiqueta;
  final TipoIconoNav icono;
}

/// Barra de navegación flotante con muesca curva animada y botón circular elevado.
class BarraNavegacionCurva extends StatefulWidget {
  const BarraNavegacionCurva({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.accentColor = AppColors.primario,
  }) : assert(destinations.length >= 2);

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<DestinoNavCurva> destinations;
  final Color accentColor;

  @override
  State<BarraNavegacionCurva> createState() => _BarraNavegacionCurvaState();
}

class _BarraNavegacionCurvaState extends State<BarraNavegacionCurva> with SingleTickerProviderStateMixin {
  static const double _protrusion = 20;
  static const double _alturaBarra = 64;
  static const double _paddingInternoH = 16;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );
  late Animation<double> _indiceAnimado = AlwaysStoppedAnimation(widget.selectedIndex.toDouble());

  @override
  void didUpdateWidget(covariant BarraNavegacionCurva oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final inicio = _indiceAnimado.value;
      _indiceAnimado = Tween<double>(
        begin: inicio,
        end: widget.selectedIndex.toDouble(),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalH = _protrusion + _alturaBarra;
    final textoTheme = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: SizedBox(
          height: totalH,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final ancho = constraints.maxWidth;
              final cantidad = widget.destinations.length;
              final anchoSlot = (ancho - _paddingInternoH * 2) / cantidad;
              final muescaMitad = math.min(34.0, anchoSlot * 0.48);
              final radioCirculo = math.min(22.0, muescaMitad - 10.0);

              return AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final pos = _indiceAnimado.value.clamp(0.0, (cantidad - 1).toDouble());
                  final centroX = _paddingInternoH + (pos + 0.5) * anchoSlot;
                  final progreso = _controller.isAnimating ? _controller.value : 1.0;
                  final impulso = math.sin(math.pi * progreso);
                  final centroY = (_protrusion + 1) - 4.0 * impulso;
                  final escalaCirculo = 1.0 + 0.08 * impulso;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Fondo blanco curvo con sombra y muesca suave
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _BarraCurvaPainter(
                            centroX: centroX,
                            topBarra: _protrusion,
                            radioCirculo: radioCirculo,
                            muescaMitad: muescaMitad,
                            paddingInternoH: _paddingInternoH,
                          ),
                        ),
                      ),

                      // Círculo flotante del ítem activo con borde en dos tonos y transición suave
                      Positioned(
                        left: centroX - radioCirculo,
                        top: centroY - radioCirculo,
                        width: radioCirculo * 2,
                        height: radioCirculo * 2,
                        child: IgnorePointer(
                          child: Transform.scale(
                            scale: escalaCirculo,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: widget.accentColor.withValues(alpha: 0.22 + 0.08 * impulso),
                                    blurRadius: 10 + 4 * impulso,
                                    offset: Offset(0, 4 + 2 * impulso),
                                  ),
                                ],
                              ),
                              child: CustomPaint(
                                painter: _AnilloCirculoPainter(color: widget.accentColor),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 220),
                                    switchInCurve: Curves.easeOutBack,
                                    switchOutCurve: Curves.easeIn,
                                    transitionBuilder: (child, anim) => FadeTransition(
                                      opacity: anim,
                                      child: ScaleTransition(
                                        scale: Tween<double>(begin: 0.72, end: 1.0).animate(anim),
                                        child: child,
                                      ),
                                    ),
                                    child: KeyedSubtree(
                                      key: ValueKey(widget.selectedIndex),
                                      child: IconoNavRedondeado(
                                        tipo: widget.destinations[widget.selectedIndex].icono,
                                        activo: true,
                                        color: widget.accentColor,
                                        tamano: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Zonas táctiles, íconos inactivos y etiquetas alineadas
                      Positioned(
                        left: _paddingInternoH,
                        right: _paddingInternoH,
                        top: _protrusion,
                        bottom: 0,
                        child: Row(
                          children: [
                            for (var i = 0; i < cantidad; i++)
                              Expanded(
                                child: _ItemNav(
                                  destino: widget.destinations[i],
                                  seleccionado: i == widget.selectedIndex,
                                  cercaniaActiva: (1 - (pos - i).abs()).clamp(0.0, 1.0),
                                  accentColor: widget.accentColor,
                                  textoTheme: textoTheme,
                                  onTap: () => widget.onDestinationSelected(i),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ItemNav extends StatelessWidget {
  const _ItemNav({
    required this.destino,
    required this.seleccionado,
    required this.cercaniaActiva,
    required this.accentColor,
    required this.textoTheme,
    required this.onTap,
  });

  final DestinoNavCurva destino;
  final bool seleccionado;
  final double cercaniaActiva;
  final Color accentColor;
  final TextTheme textoTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final opacidadInactivo = (1 - cercaniaActiva * 1.4).clamp(0.0, 1.0);
    return Semantics(
      button: true,
      selected: seleccionado,
      label: destino.etiqueta,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Center(
                  child: Opacity(
                    opacity: opacidadInactivo,
                    child: Transform.translate(
                      offset: Offset(0, -6 * cercaniaActiva),
                      child: IconoNavRedondeado(
                        tipo: destino.icono,
                        activo: false,
                        color: AppColors.textoSecundario,
                        tamano: 20,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    style: (textoTheme.labelSmall ?? const TextStyle()).copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                      fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
                      color: seleccionado ? AppColors.texto : AppColors.textoSecundario,
                    ),
                    child: Text(
                      destino.etiqueta,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarraCurvaPainter extends CustomPainter {
  const _BarraCurvaPainter({
    required this.centroX,
    required this.topBarra,
    required this.radioCirculo,
    required this.muescaMitad,
    required this.paddingInternoH,
  });

  final double centroX;
  final double topBarra;
  final double radioCirculo;
  final double muescaMitad;
  final double paddingInternoH;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rTop = math.min(paddingInternoH, 16.0);
    const rBottom = 22.0;
    final profundidad = radioCirculo + 8.0;
    final x0 = centroX - muescaMitad;
    final x4 = centroX + muescaMitad;
    final yMid = topBarra + profundidad;

    final path = Path()
      ..moveTo(0, topBarra + rTop)
      ..quadraticBezierTo(0, topBarra, rTop, topBarra)
      ..lineTo(x0, topBarra)
      ..cubicTo(
        x0 + muescaMitad * 0.22,
        topBarra,
        x0 + muescaMitad * 0.30,
        yMid,
        centroX,
        yMid,
      )
      ..cubicTo(
        x4 - muescaMitad * 0.30,
        yMid,
        x4 - muescaMitad * 0.22,
        topBarra,
        x4,
        topBarra,
      )
      ..lineTo(w - rTop, topBarra)
      ..quadraticBezierTo(w, topBarra, w, topBarra + rTop)
      ..lineTo(w, h - rBottom)
      ..quadraticBezierTo(w, h, w - rBottom, h)
      ..lineTo(rBottom, h)
      ..quadraticBezierTo(0, h, 0, h - rBottom)
      ..close();

    // Sombra suave flotante
    final shadowPaint = Paint()
      ..color = AppColors.primario.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(path.shift(const Offset(0, 4)), shadowPaint);

    // Superficie blanca limpia
    canvas.drawPath(path, Paint()..color = Colors.white);

    // Borde sutil para contraste en fondo crema
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.borde.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _BarraCurvaPainter oldDelegate) =>
      oldDelegate.centroX != centroX ||
      oldDelegate.topBarra != topBarra ||
      oldDelegate.radioCirculo != radioCirculo ||
      oldDelegate.muescaMitad != muescaMitad;
}

class _AnilloCirculoPainter extends CustomPainter {
  const _AnilloCirculoPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = size.width / 2 - 1.5;

    // Fondo blanco del botón circular
    canvas.drawCircle(centro, radio, Paint()..color = Colors.white);

    // Borde completo sutil
    canvas.drawCircle(
      centro,
      radio,
      Paint()
        ..color = color.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Arco inferior grueso característico del diseño
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio),
      math.pi * 0.08,
      math.pi * 0.84,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.2,
    );
  }

  @override
  bool shouldRepaint(covariant _AnilloCirculoPainter oldDelegate) => oldDelegate.color != color;
}

/// Dibuja los íconos de navegación con trazos curvos redondeados y relleno duotone cuando están activos.
class IconoNavRedondeado extends StatelessWidget {
  const IconoNavRedondeado({
    super.key,
    required this.tipo,
    required this.activo,
    required this.color,
    this.tamano = 22,
  });

  final TipoIconoNav tipo;
  final bool activo;
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: tamano,
      child: CustomPaint(
        painter: _IconoNavPainter(tipo: tipo, activo: activo, color: color),
      ),
    );
  }
}

class _IconoNavPainter extends CustomPainter {
  const _IconoNavPainter({
    required this.tipo,
    required this.activo,
    required this.color,
  });

  final TipoIconoNav tipo;
  final bool activo;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = activo ? 2.0 : 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    switch (tipo) {
      case TipoIconoNav.inicio:
        _pintarInicio(canvas, stroke, fill);
      case TipoIconoNav.movimientos:
        _pintarMovimientos(canvas, stroke, fill);
      case TipoIconoNav.diezmos:
        _pintarDiezmos(canvas, stroke, fill);
      case TipoIconoNav.metas:
        _pintarMetas(canvas, stroke, fill);
      case TipoIconoNav.reportes:
        _pintarReportes(canvas, stroke, fill);
      case TipoIconoNav.resumen:
        _pintarResumen(canvas, stroke, fill);
      case TipoIconoNav.usuarios:
        _pintarUsuarios(canvas, stroke, fill);
      case TipoIconoNav.iglesias:
        _pintarIglesias(canvas, stroke, fill);
      case TipoIconoNav.integraciones:
        _pintarIntegraciones(canvas, stroke, fill);
    }

    canvas.restore();
  }

  void _pintarInicio(Canvas canvas, Paint stroke, Paint fill) {
    final casa = Path()
      ..moveTo(4.0, 10.6)
      ..quadraticBezierTo(4.0, 9.4, 5.0, 8.6)
      ..lineTo(10.6, 4.1)
      ..quadraticBezierTo(12.0, 3.0, 13.4, 4.1)
      ..lineTo(19.0, 8.6)
      ..quadraticBezierTo(20.0, 9.4, 20.0, 10.6)
      ..lineTo(20.0, 17.6)
      ..quadraticBezierTo(20.0, 20.2, 17.4, 20.2)
      ..lineTo(6.6, 20.2)
      ..quadraticBezierTo(4.0, 20.2, 4.0, 17.6)
      ..close();

    if (activo) canvas.drawPath(casa, fill);
    canvas.drawPath(casa, stroke);

    final puerta = Path()
      ..moveTo(9.8, 20.2)
      ..lineTo(9.8, 15.2)
      ..quadraticBezierTo(9.8, 13.2, 12.0, 13.2)
      ..quadraticBezierTo(14.2, 13.2, 14.2, 15.2)
      ..lineTo(14.2, 20.2);
    canvas.drawPath(puerta, stroke);
  }

  void _pintarMovimientos(Canvas canvas, Paint stroke, Paint fill) {
    // Flecha superior derecha (suave)
    final arriba = Path()
      ..moveTo(4.5, 8.5)
      ..lineTo(18.5, 8.5)
      ..moveTo(15.2, 5.2)
      ..quadraticBezierTo(17.5, 7.3, 19.2, 8.5)
      ..quadraticBezierTo(17.5, 9.7, 15.2, 11.8);
    canvas.drawPath(arriba, stroke);

    // Flecha inferior izquierda (en tono suave cuando está activa, estilo duotone)
    final abajoPaint = activo
        ? (Paint()
          ..color = color.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round)
        : stroke;
    final abajo = Path()
      ..moveTo(19.5, 15.5)
      ..lineTo(5.5, 15.5)
      ..moveTo(8.8, 12.2)
      ..quadraticBezierTo(6.5, 14.3, 4.8, 15.5)
      ..quadraticBezierTo(6.5, 16.7, 8.8, 18.8);
    canvas.drawPath(abajo, abajoPaint);
  }

  void _pintarDiezmos(Canvas canvas, Paint stroke, Paint fill) {
    final corazon = Path()
      ..moveTo(12.0, 20.0)
      ..cubicTo(6.5, 16.5, 3.6, 13.0, 3.6, 9.1)
      ..cubicTo(3.6, 6.2, 5.9, 4.2, 8.5, 4.2)
      ..cubicTo(10.2, 4.2, 11.4, 5.1, 12.0, 6.3)
      ..cubicTo(12.6, 5.1, 13.8, 4.2, 15.5, 4.2)
      ..cubicTo(18.1, 4.2, 20.4, 6.2, 20.4, 9.1)
      ..cubicTo(20.4, 13.0, 17.5, 16.5, 12.0, 20.0)
      ..close();

    if (activo) canvas.drawPath(corazon, fill);
    canvas.drawPath(corazon, stroke);

    // Detalle curvo interior suave
    final brillo = Path()
      ..moveTo(7.4, 7.6)
      ..quadraticBezierTo(6.4, 8.4, 6.5, 9.8);
    canvas.drawPath(brillo, stroke);
  }

  void _pintarMetas(Canvas canvas, Paint stroke, Paint fill) {
    // Bandera ondeada con bordes completamente redondeados
    final tela = Path()
      ..moveTo(6.5, 5.2)
      ..quadraticBezierTo(9.8, 3.7, 12.8, 5.0)
      ..quadraticBezierTo(15.8, 6.2, 18.8, 4.8)
      ..quadraticBezierTo(19.6, 4.5, 19.6, 5.5)
      ..lineTo(19.6, 12.4)
      ..quadraticBezierTo(19.6, 13.2, 18.6, 13.6)
      ..quadraticBezierTo(15.6, 14.8, 12.8, 13.6)
      ..quadraticBezierTo(9.8, 12.3, 6.5, 13.8)
      ..close();

    if (activo) canvas.drawPath(tela, fill);
    canvas.drawPath(tela, stroke);

    // Asta redondeada
    canvas.drawLine(const Offset(6.5, 4.5), const Offset(6.5, 20.0), stroke);
  }

  void _pintarReportes(Canvas canvas, Paint stroke, Paint fill) {
    // Gráfico circular redondeado (sin esquinas cuadradas)
    final arcoPrincipal = Path()
      ..moveTo(11.2, 12.2)
      ..lineTo(11.2, 4.4)
      ..arcTo(const Rect.fromLTWH(3.4, 4.4, 15.6, 15.6), -math.pi / 2, -math.pi * 1.48, false)
      ..close();

    if (activo) canvas.drawPath(arcoPrincipal, fill);
    canvas.drawPath(arcoPrincipal, stroke);

    // Porción destacada redondeada arriba a la derecha
    final porcion = Path()
      ..moveTo(13.8, 10.2)
      ..lineTo(13.8, 3.6)
      ..arcTo(const Rect.fromLTWH(7.2, 3.6, 13.2, 13.2), -math.pi / 2, math.pi / 2, false)
      ..close();

    if (activo) canvas.drawPath(porcion, fill);
    canvas.drawPath(porcion, stroke);
  }

  void _pintarResumen(Canvas canvas, Paint stroke, Paint fill) {
    // 4 cápsulas/círculos suaves en vez de cuadros rectos
    const r = Radius.circular(3.8);
    final cajas = [
      RRect.fromRectAndRadius(const Rect.fromLTWH(4.0, 4.0, 6.8, 6.8), r),
      RRect.fromRectAndRadius(const Rect.fromLTWH(13.2, 4.0, 6.8, 6.8), r),
      RRect.fromRectAndRadius(const Rect.fromLTWH(4.0, 13.2, 6.8, 6.8), r),
      RRect.fromRectAndRadius(const Rect.fromLTWH(13.2, 13.2, 6.8, 6.8), r),
    ];
    for (var i = 0; i < cajas.length; i++) {
      if (activo && (i == 0 || i == 3)) canvas.drawRRect(cajas[i], fill);
      canvas.drawRRect(cajas[i], stroke);
    }
  }

  void _pintarUsuarios(Canvas canvas, Paint stroke, Paint fill) {
    const centro = Offset(12, 12);
    if (activo) canvas.drawCircle(centro, 8.8, fill);
    canvas.drawCircle(centro, 8.8, stroke);
    canvas.drawCircle(const Offset(12, 9.5), 2.7, stroke);

    final hombros = Path()
      ..moveTo(7.4, 18.2)
      ..quadraticBezierTo(12, 14.2, 16.6, 18.2);
    canvas.drawPath(hombros, stroke);
  }

  void _pintarIglesias(Canvas canvas, Paint stroke, Paint fill) {
    final cuerpo = Path()
      ..moveTo(5.2, 19.8)
      ..lineTo(5.2, 11.8)
      ..quadraticBezierTo(5.2, 10.6, 6.3, 9.9)
      ..lineTo(10.8, 7.2)
      ..quadraticBezierTo(12.0, 6.5, 13.2, 7.2)
      ..lineTo(17.7, 9.9)
      ..quadraticBezierTo(18.8, 10.6, 18.8, 11.8)
      ..lineTo(18.8, 19.8)
      ..quadraticBezierTo(18.8, 20.4, 18.0, 20.4)
      ..lineTo(6.0, 20.4)
      ..quadraticBezierTo(5.2, 20.4, 5.2, 19.8)
      ..close();

    if (activo) canvas.drawPath(cuerpo, fill);
    canvas.drawPath(cuerpo, stroke);

    // Cruz suave en la cima y puerta arqueada
    canvas
      ..drawLine(const Offset(12, 2.8), const Offset(12, 6.5), stroke)
      ..drawLine(const Offset(10.2, 4.4), const Offset(13.8, 4.4), stroke);

    final puerta = Path()
      ..moveTo(10.0, 20.4)
      ..lineTo(10.0, 15.6)
      ..quadraticBezierTo(10.0, 13.6, 12.0, 13.6)
      ..quadraticBezierTo(14.0, 13.6, 14.0, 15.6)
      ..lineTo(14.0, 20.4);
    canvas.drawPath(puerta, stroke);
  }

  void _pintarIntegraciones(Canvas canvas, Paint stroke, Paint fill) {
    // Nodos conectados suaves
    final c1 = const Offset(7.2, 12.0);
    final c2 = const Offset(16.6, 6.8);
    final c3 = const Offset(16.6, 17.2);

    canvas
      ..drawLine(const Offset(9.5, 10.7), const Offset(14.3, 8.1), stroke)
      ..drawLine(const Offset(9.5, 13.3), const Offset(14.3, 15.9), stroke);

    for (final c in [c1, c2, c3]) {
      if (activo) canvas.drawCircle(c, 2.7, fill);
      canvas.drawCircle(c, 2.7, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _IconoNavPainter oldDelegate) =>
      oldDelegate.tipo != tipo || oldDelegate.activo != activo || oldDelegate.color != color;
}
