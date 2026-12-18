import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/datos_cambiados.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/componentes.dart';
import '../../domain/entities/movimiento.dart';
import '../../domain/entities/tipo_movimiento.dart';
import '../bloc/movimientos_bloc.dart';
import '../widgets/formulario_movimiento.dart';
import '../widgets/menu_fab_movimiento.dart';
import '../widgets/movimiento_tile.dart';
import '../widgets/tipo_movimiento_ui.dart';

/// Movimientos: la única pantalla que captura dinero (Lucas 16:10).
class MovimientosPage extends StatelessWidget {
  const MovimientosPage({super.key, this.crearRegistroBloc});

  /// Fábrica opcional para pruebas de widget sin depender de GetIt global.
  final CreadorRegistroBloc? crearRegistroBloc;

  static const _filtrosPrincipales = <(String, TipoMovimiento?)>[
    ('Todos', null),
    ('Ingresos', TipoMovimiento.ingreso),
    ('Gastos', TipoMovimiento.gasto),
  ];

  static const _filtrosSecundarios = <(String, TipoMovimiento)>[
    ('Diezmos', TipoMovimiento.diezmo),
    ('Ofrendas', TipoMovimiento.ofrenda),
    ('Deudas', TipoMovimiento.pagoDeuda),
    ('Metas', TipoMovimiento.aporteMeta),
  ];

  Future<void> _nuevo(BuildContext context, TipoMovimiento tipo) async {
    final bloc = context.read<MovimientosBloc>();
    final guardado = await mostrarModalNuevoMovimiento(
      context,
      tipo: tipo,
      crearBloc: crearRegistroBloc,
    );
    if (guardado == true && context.mounted) {
      avisar(context, 'Movimiento guardado');
      bloc.add(const MovimientosSolicitados());
    }
  }

  Future<void> _mostrarMasFiltros(BuildContext context, TipoMovimiento? actual) async {
    final bloc = context.read<MovimientosBloc>();
    final elegido = await showModalBottomSheet<_FiltroElegido>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.superficie,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Más filtros', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              for (final (_, tipo) in _filtrosSecundarios)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: tipo.color.withValues(alpha: 0.14),
                    child: Icon(tipo.icono, color: tipo.color, size: 20),
                  ),
                  title: Text(tipo.etiqueta),
                  trailing: actual == tipo ? const Icon(Icons.check_rounded, color: AppColors.primario) : null,
                  onTap: () => Navigator.pop(context, _FiltroElegido(tipo)),
                ),
              if (actual != null && _filtrosSecundarios.any((e) => e.$2 == actual)) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.chip,
                    child: Icon(Icons.clear_all_rounded, color: AppColors.textoSecundario, size: 20),
                  ),
                  title: const Text('Ver todos'),
                  onTap: () => Navigator.pop(context, const _FiltroElegido(null)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (elegido == null || !context.mounted) return;
    bloc.add(MovimientosFiltroCambiado(elegido.tipo));
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return ContenedorFabMovimientos(
      onSeleccionar: (tipo) => _nuevo(context, tipo),
      builder: (context, fabAncla) => Scaffold(
        appBar: AppBar(
          toolbarHeight: 62,
          titleSpacing: 20,
          title: Text('Movimientos', style: texto.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        ),
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          child: fabAncla,
        ),
        body: BlocListener<MovimientosBloc, MovimientosState>(
          listenWhen: (a, b) => (b.error != null && a.error != b.error && b.items.isNotEmpty) || (!a.eliminado && b.eliminado),
          listener: (context, state) {
            avisar(context, state.eliminado ? 'Movimiento eliminado' : state.error!, error: !state.eliminado);
            if (state.eliminado) datosCambiados.avisar(context.read<MovimientosBloc>());
          },
          child: BlocBuilder<MovimientosBloc, MovimientosState>(
            builder: (context, state) {
              return Column(
                children: [
                  _BarraFiltros(
                    actual: state.filtro,
                    principales: _filtrosPrincipales,
                    secundarios: _filtrosSecundarios,
                    onSeleccionar: (tipo) => context.read<MovimientosBloc>().add(MovimientosFiltroCambiado(tipo)),
                    onMas: () => _mostrarMasFiltros(context, state.filtro),
                  ),
                  Expanded(child: _Contenido(state: state, texto: texto)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FiltroElegido {
  const _FiltroElegido(this.tipo);

  final TipoMovimiento? tipo;
}

class _BarraFiltros extends StatelessWidget {
  const _BarraFiltros({
    required this.actual,
    required this.principales,
    required this.secundarios,
    required this.onSeleccionar,
    required this.onMas,
  });

  final TipoMovimiento? actual;
  final List<(String, TipoMovimiento?)> principales;
  final List<(String, TipoMovimiento)> secundarios;
  final ValueChanged<TipoMovimiento?> onSeleccionar;
  final VoidCallback onMas;

  @override
  Widget build(BuildContext context) {
    final secundarioActivo = secundarios.where((e) => e.$2 == actual).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
      child: Row(
        children: [
          for (final (etiqueta, tipo) in principales) ...[
            Expanded(
              child: _PillFiltro(
                etiqueta: etiqueta,
                seleccionado: actual == tipo,
                onTap: () => onSeleccionar(tipo),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: _PillFiltro(
              etiqueta: secundarioActivo?.$1 ?? 'Más',
              seleccionado: secundarioActivo != null,
              conMenu: true,
              onTap: onMas,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillFiltro extends StatelessWidget {
  const _PillFiltro({
    required this.etiqueta,
    required this.seleccionado,
    required this.onTap,
    this.conMenu = false,
  });

  final String etiqueta;
  final bool seleccionado;
  final VoidCallback onTap;
  final bool conMenu;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final fg = seleccionado ? Colors.white : AppColors.textoSecundario;
    return Material(
      color: seleccionado ? AppColors.primario : AppColors.superficie,
      shape: StadiumBorder(
        side: BorderSide(color: seleccionado ? AppColors.primario : AppColors.borde),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  etiqueta,
                  maxLines: 1,
                  softWrap: false,
                  style: texto.labelLarge?.copyWith(
                    color: fg,
                    fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                if (conMenu) ...[
                  const SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 17, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.state, required this.texto});

  final MovimientosState state;
  final TextTheme texto;

  @override
  Widget build(BuildContext context) {
    if (state.items.isEmpty) {
      return switch (state.estado) {
        EstadoCarga.inicial || EstadoCarga.cargando => const Center(child: CircularProgressIndicator()),
        EstadoCarga.fallo => MensajeCentrado(
            icono: Icons.cloud_off_rounded,
            texto: state.error ?? 'No se pudo cargar',
            accion: 'Reintentar',
            onAccion: () => context.read<MovimientosBloc>().add(const MovimientosSolicitados()),
          ),
        EstadoCarga.exito => const MensajeCentrado(
            icono: Icons.receipt_long_rounded,
            texto: 'Aún no hay movimientos. Registra tu primer ingreso con el botón +',
          ),
      };
    }

    final grupos = state.porFecha.entries.toList();
    return RefreshIndicator(
      onRefresh: () async => context.read<MovimientosBloc>().add(const MovimientosSolicitados()),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) {
            context.read<MovimientosBloc>().add(const MovimientosMasSolicitados());
          }
          return false;
        },
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 96 + MediaQuery.paddingOf(context).bottom),
          itemCount: grupos.length + (state.hayMas ? 1 : 0),
          itemBuilder: (context, i) {
            if (i == grupos.length) {
              return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
            }
            final grupo = grupos[i];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(4, i == 0 ? 4 : 16, 4, 8),
                  child: Text(
                    Formato.fechaCorta(grupo.key).toUpperCase(),
                    style: texto.labelSmall?.copyWith(
                      color: AppColors.textoSecundario,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Tarjeta(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var j = 0; j < grupo.value.length; j++) ...[
                        if (j > 0)
                          Divider(
                            height: 1,
                            thickness: 1,
                            indent: 16,
                            endIndent: 16,
                            color: AppColors.borde.withValues(alpha: 0.65),
                          ),
                        MovimientoTile(
                          movimiento: grupo.value[j],
                          onTap: () => _detalle(context, grupo.value[j]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Detalle del movimiento con la opción de eliminarlo (un registro financiero se borra de forma lógica).
  Future<void> _detalle(BuildContext context, Movimiento m) async {
    final bloc = context.read<MovimientosBloc>();
    final eliminar = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.superficie,
      builder: (context) => _DetalleMovimiento(movimiento: m),
    );
    if (eliminar != true || !context.mounted) return;
    if (await confirmar(context,
        titulo: 'Eliminar movimiento',
        mensaje: m.tipo == TipoMovimiento.ingreso
            ? 'También se anulará el diezmo y la ofrenda que quedaron apartados por este ingreso, si aún no los entregaste.'
            : 'Se quitará de tus listas y tus saldos se recalcularán.',
        aceptar: 'Eliminar')) {
      bloc.add(MovimientoEliminacionSolicitada(m.id));
    }
  }
}

class _DetalleMovimiento extends StatelessWidget {
  const _DetalleMovimiento({required this.movimiento});

  final Movimiento movimiento;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = movimiento;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: m.tipo.color.withValues(alpha: 0.14), child: Icon(m.tipo.icono, color: m.tipo.color)),
                const SizedBox(width: 12),
                Expanded(child: Text(m.descripcion ?? m.tipo.etiqueta, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 16),
            FilaDato('Tipo', m.tipo.etiqueta),
            FilaDato('Monto', Formato.moneda(m.monto), destacado: true),
            FilaDato('Fecha', Formato.fechaLarga(m.fecha)),
            if (m.tipo == TipoMovimiento.gasto) FilaDato('Presupuestado', m.esPresupuestado ? 'Sí' : 'No, fue un imprevisto'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.rojo),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Eliminar'),
            ),
          ],
        ),
      ),
    );
  }
}
