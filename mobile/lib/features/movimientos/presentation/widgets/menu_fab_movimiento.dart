import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/tipo_movimiento.dart';
import 'tipo_movimiento_ui.dart';

/// Envuelve la vista de Movimientos para desplegar las 4 opciones rápidas
/// directamente encima del botón `+` en lugar de abrir un panel desde abajo.
class ContenedorFabMovimientos extends StatefulWidget {
  const ContenedorFabMovimientos({
    super.key,
    required this.onSeleccionar,
    required this.builder,
  });

  final ValueChanged<TipoMovimiento> onSeleccionar;
  final Widget Function(BuildContext context, Widget fabAncla) builder;

  /// Tipos rápidos accesibles desde `+`. El diezmo se entrega desde Diezmos.
  static const List<TipoMovimiento> tipos = [
    TipoMovimiento.ingreso,
    TipoMovimiento.gasto,
    TipoMovimiento.pagoDeuda,
    TipoMovimiento.aporteMeta,
  ];

  @override
  State<ContenedorFabMovimientos> createState() => _ContenedorFabMovimientosState();
}

class _ContenedorFabMovimientosState extends State<ContenedorFabMovimientos>
    with SingleTickerProviderStateMixin {
  final _link = LayerLink();
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  bool _abierto = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _alternar() {
    if (_abierto) {
      _cerrar();
    } else {
      setState(() => _abierto = true);
      _controller.forward();
    }
  }

  void _cerrar() {
    if (!_abierto) return;
    setState(() => _abierto = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final fabAncla = CompositedTransformTarget(
      link: _link,
      child: const SizedBox.square(dimension: 56),
    );

    return PopScope(
      canPop: !_abierto,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _abierto) _cerrar();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final mostrandoMenu = _abierto || !_controller.isDismissed;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              if (mostrandoMenu)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: !_abierto,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _cerrar,
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: 0.30 * _controller.value),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CompositedTransformFollower(
                    link: _link,
                    showWhenUnlinked: false,
                    targetAnchor: Alignment.bottomRight,
                    followerAnchor: Alignment.bottomRight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (mostrandoMenu) ...[
                          IgnorePointer(
                            ignoring: !_abierto,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var i = 0; i < ContenedorFabMovimientos.tipos.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 10),
                                  _OpcionAnimada(
                                    animacion: _controller,
                                    indiceDesdeAbajo: ContenedorFabMovimientos.tipos.length - 1 - i,
                                    tipo: ContenedorFabMovimientos.tipos[i],
                                    onTap: () {
                                      final elegida = ContenedorFabMovimientos.tipos[i];
                                      _cerrar();
                                      widget.onSeleccionar(elegida);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        FloatingActionButton(
                          heroTag: null,
                          onPressed: _alternar,
                          tooltip: _abierto ? 'Cerrar opciones' : 'Nuevo movimiento',
                          child: Transform.rotate(
                            angle: _controller.value * math.pi / 4,
                            child: const Icon(Icons.add_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: widget.builder(context, fabAncla),
      ),
    );
  }
}

class _OpcionAnimada extends StatelessWidget {
  const _OpcionAnimada({
    required this.animacion,
    required this.indiceDesdeAbajo,
    required this.tipo,
    required this.onTap,
  });

  final Animation<double> animacion;
  final int indiceDesdeAbajo;
  final TipoMovimiento tipo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inicio = (indiceDesdeAbajo * 0.08).clamp(0.0, 0.35);
    final fin = (inicio + 0.65).clamp(0.0, 1.0);
    final t = Interval(inicio, fin, curve: Curves.easeOutCubic).transform(animacion.value);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, 14 * (1 - t)),
        child: Transform.scale(
          scale: 0.88 + 0.12 * t,
          alignment: Alignment.centerRight,
          child: _OpcionFabMovimiento(tipo: tipo, onTap: onTap),
        ),
      ),
    );
  }
}

class _OpcionFabMovimiento extends StatelessWidget {
  const _OpcionFabMovimiento({required this.tipo, required this.onTap});

  final TipoMovimiento tipo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: AppColors.superficie,
            elevation: 4,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.borde),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Text(
                  tipo.etiqueta,
                  style: texto.labelLarge?.copyWith(
                    color: AppColors.texto,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Centra el círculo de 46 px respecto al FAB de 56 px situado debajo.
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: Material(
              color: AppColors.superficie,
              elevation: 4,
              shadowColor: Colors.black26,
              shape: CircleBorder(
                side: BorderSide(color: tipo.color.withValues(alpha: 0.35), width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: SizedBox.square(
                  dimension: 46,
                  child: ColoredBox(
                    color: tipo.color.withValues(alpha: 0.12),
                    child: Icon(tipo.icono, color: tipo.color, size: 22),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
