import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/datos_cambiados.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/colores.dart';
import '../../../../core/utils/entrada.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/widgets/componentes.dart';
import '../../../mayordomia/domain/entities/desglose_ingreso.dart';
import '../../domain/entities/tipo_movimiento.dart';
import '../bloc/registro_movimiento_bloc.dart';
import 'tipo_movimiento_ui.dart';

typedef CreadorRegistroBloc = RegistroMovimientoBloc Function(
  TipoMovimiento tipo,
  PreseleccionMovimiento preseleccion,
);

/// Abre el formulario de nuevo movimiento como modal sobre la pantalla actual,
/// evitando transiciones lentas a otra página.
Future<bool?> mostrarModalNuevoMovimiento(
  BuildContext context, {
  required TipoMovimiento tipo,
  String? metaId,
  String? deudaId,
  CreadorRegistroBloc? crearBloc,
}) {
  final fabrica = crearBloc ?? (t, p) => sl<RegistroMovimientoBloc>(param1: t, param2: p);
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar formulario',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 190),
    useRootNavigator: true,
    pageBuilder: (dialogContext, animation, secondaryAnimation) => BlocProvider(
      create: (_) => fabrica(
        tipo,
        PreseleccionMovimiento(metaId: metaId, deudaId: deudaId),
      )..add(const RegistroIniciado()),
      child: const _ModalNuevoMovimiento(),
    ),
    transitionBuilder: (_, animation, _, child) {
      final curva = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curva,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curva),
          child: child,
        ),
      );
    },
  );
}

class _ModalNuevoMovimiento extends StatefulWidget {
  const _ModalNuevoMovimiento();

  @override
  State<_ModalNuevoMovimiento> createState() => _ModalNuevoMovimientoState();
}

class _ModalNuevoMovimientoState extends State<_ModalNuevoMovimiento> {
  final _monto = TextEditingController();

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  void _ponerMonto(double valor) {
    _monto.text = montoParaCampo(valor);
    context.read<RegistroMovimientoBloc>().add(RegistroMontoCambiado(valor));
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return BlocConsumer<RegistroMovimientoBloc, RegistroMovimientoState>(
      listenWhen: (a, b) => a.guardado != b.guardado,
      listener: (context, state) {
        if (state.guardado != null) {
          datosCambiados.avisar(context.read<RegistroMovimientoBloc>());
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final bloc = context.read<RegistroMovimientoBloc>();
        final barraEstado = MediaQuery.viewPaddingOf(context).top;
        final maxAlto = MediaQuery.sizeOf(context).height * 0.84;
        return Dialog(
          backgroundColor: AppColors.fondo,
          elevation: 8,
          clipBehavior: Clip.antiAlias,
          insetPadding: EdgeInsets.fromLTRB(16, barraEstado + 14, 16, 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppColors.borde),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 480, maxHeight: maxAlto),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: state.tipo.color.withValues(alpha: 0.14),
                        child: Icon(state.tipo.icono, color: state.tipo.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          state.tipo.tituloFormulario,
                          style: texto.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cerrar',
                        onPressed: state.enviando ? null : () => Navigator.of(context).pop(false),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, thickness: 1, color: AppColors.borde.withValues(alpha: 0.65)),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.error != null) ...[
                          Tarjeta(
                            color: AppColors.rojoTinte,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: AppColors.rojo, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    state.error!,
                                    style: texto.bodyMedium?.copyWith(
                                      color: AppColors.rojo,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        CamposRegistroMovimiento(
                          state: state,
                          montoController: _monto,
                          onUsarCuota: _ponerMonto,
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, thickness: 1, color: AppColors.borde.withValues(alpha: 0.5)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                  child: FilledButton(
                    onPressed: state.puedeEnviar ? () => bloc.add(const RegistroEnviado()) : null,
                    child: state.enviando
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Campos compartidos por el modal de registro y la ruta de respaldo.
class CamposRegistroMovimiento extends StatelessWidget {
  const CamposRegistroMovimiento({
    super.key,
    required this.state,
    required this.montoController,
    required this.onUsarCuota,
  });

  final RegistroMovimientoState state;
  final TextEditingController montoController;
  final ValueChanged<double> onUsarCuota;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RegistroMovimientoBloc>();
    final texto = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Monto', style: texto.labelLarge?.copyWith(color: AppColors.textoSecundario)),
        const SizedBox(height: 6),
        TextField(
          controller: montoController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [formatoMonto],
          style: texto.displaySmall?.copyWith(fontWeight: FontWeight.w800),
          decoration: const InputDecoration(prefixText: 'S/ ', hintText: '0.00'),
          onChanged: (v) => bloc.add(RegistroMontoCambiado(parseMonto(v) ?? 0)),
        ),
        const SizedBox(height: 16),
        if (state.desglose != null) _DesgloseCard(desglose: state.desglose!),
        if (state.cargandoOpciones)
          const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
        if (state.tipo == TipoMovimiento.gasto && !state.cargandoOpciones) _SeccionGasto(state: state),
        if (state.tipo == TipoMovimiento.aporteMeta && !state.cargandoOpciones) _SeccionAporte(state: state),
        if (state.tipo == TipoMovimiento.pagoDeuda && !state.cargandoOpciones)
          _SeccionPago(state: state, alUsarCuota: onUsarCuota),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            labelText: state.tipo == TipoMovimiento.ofrenda
                ? 'Proyecto o destino (opcional)'
                : 'Descripción (opcional)',
          ),
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => bloc.add(RegistroDatosCambiados(descripcion: v)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_month_rounded),
          title: Text(Formato.fechaCorta(state.fecha)),
          subtitle: const Text('Fecha'),
          onTap: () async {
            final fecha = await seleccionarFechaRueda(
              context,
              titulo: 'Fecha del movimiento',
              initialDate: state.fecha,
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 1)),
            );
            if (fecha != null) bloc.add(RegistroDatosCambiados(fecha: fecha));
          },
        ),
      ],
    );
  }
}

/// El diezmo se muestra antes de confirmar, no después (spec 4.4 y 4.5).
class _DesgloseCard extends StatelessWidget {
  const _DesgloseCard({required this.desglose});

  final DesgloseIngreso desglose;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Tarjeta(
      color: AppColors.terracotaTinte,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Primero lo de Dios', style: texto.labelLarge?.copyWith(color: AppColors.terracotaOscuro)),
          const SizedBox(height: 8),
          FilaDato('Diezmo (${desglose.pctDiezmo.toStringAsFixed(0)}%)', Formato.moneda(desglose.diezmo)),
          if (desglose.ofrenda > 0)
            FilaDato('Ofrenda (${desglose.pctOfrenda.toStringAsFixed(0)}%)', Formato.moneda(desglose.ofrenda)),
          const Divider(),
          FilaDato('Disponible', Formato.moneda(desglose.disponible), destacado: true),
          const SizedBox(height: 4),
          Text('Proverbios 3:9', style: texto.labelSmall?.copyWith(color: AppColors.terracota)),
        ],
      ),
    );
  }
}

class _SeccionGasto extends StatelessWidget {
  const _SeccionGasto({required this.state});

  final RegistroMovimientoState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RegistroMovimientoBloc>();
    final linea = state.presupuestoElegido;
    final restante = linea == null ? null : linea.restante - state.monto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Categoría', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textoSecundario)),
        const SizedBox(height: 8),
        if (state.categorias.isEmpty)
          const Tarjeta(
            child: Text('Aún no tienes categorías de gasto. Créalas en Configuración → Categorías y presupuesto.'),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in state.categorias)
                ChoiceChip(
                  avatar: CircleAvatar(radius: 6, backgroundColor: colorDeHex(c.color)),
                  label: Text(c.nombre),
                  selected: state.categoriaId == c.id,
                  onSelected: (_) => bloc.add(RegistroDatosCambiados(categoriaId: c.id)),
                ),
            ],
          ),
        if (linea != null && linea.planeado > 0 && restante != null) ...[
          const SizedBox(height: 12),
          Tarjeta(
            color: restante >= 0 ? AppColors.verdeTinte : AppColors.rojoTinte,
            child: Text(
              restante >= 0
                  ? 'Te quedarán ${Formato.moneda(restante)} de ${linea.nombre} este mes.'
                  : 'Superarás el presupuesto de ${linea.nombre} por ${Formato.moneda(-restante)}.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: restante >= 0 ? AppColors.verde : AppColors.rojo,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Fue un gasto imprevisto'),
          subtitle: const Text('No lo tenías presupuestado'),
          value: state.esImprevisto,
          onChanged: (v) => bloc.add(RegistroDatosCambiados(esImprevisto: v)),
        ),
      ],
    );
  }
}

class _SeccionAporte extends StatelessWidget {
  const _SeccionAporte({required this.state});

  final RegistroMovimientoState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RegistroMovimientoBloc>();
    final t = Theme.of(context).textTheme;
    final elegida = state.metas.where((m) => m.id == state.metaId).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('¿A qué meta?', style: t.labelLarge?.copyWith(color: AppColors.textoSecundario)),
        const SizedBox(height: 8),
        if (state.metas.isEmpty)
          const Tarjeta(child: Text('No tienes metas activas. Crea una en la pestaña Metas.'))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in state.metas)
                ChoiceChip(
                  label: Text('${m.nombre} · ${Formato.porcentaje(m.porcentaje)}'),
                  selected: state.metaId == m.id,
                  onSelected: (_) => bloc.add(RegistroDatosCambiados(metaId: m.id)),
                ),
            ],
          ),
        if (elegida != null) ...[
          const SizedBox(height: 12),
          Tarjeta(
            child: Column(
              children: [
                FilaDato('Llevas', Formato.moneda(elegida.montoActual)),
                FilaDato('Te faltan', Formato.moneda(elegida.restante)),
                if (elegida.aporteMensualSugerido != null)
                  FilaDato('Sugerido al mes', Formato.moneda(elegida.aporteMensualSugerido!)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SeccionPago extends StatelessWidget {
  const _SeccionPago({required this.state, required this.alUsarCuota});

  final RegistroMovimientoState state;
  final ValueChanged<double> alUsarCuota;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RegistroMovimientoBloc>();
    final t = Theme.of(context).textTheme;
    final elegida = state.deudas.where((d) => d.id == state.deudaId).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('¿Qué deuda pagas?', style: t.labelLarge?.copyWith(color: AppColors.textoSecundario)),
        const SizedBox(height: 8),
        if (state.deudas.isEmpty)
          const Tarjeta(child: Text('No tienes deudas activas registradas. Regístrala en Metas → Deudas.'))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in state.deudas)
                ChoiceChip(
                  label: Text('${d.nombre} · ${Formato.moneda(d.saldoActual)}'),
                  selected: state.deudaId == d.id,
                  onSelected: (_) => bloc.add(RegistroDatosCambiados(deudaId: d.id)),
                ),
            ],
          ),
        if (elegida != null) ...[
          const SizedBox(height: 12),
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilaDato('Saldo pendiente', Formato.moneda(elegida.saldoActual)),
                FilaDato('Cuota mensual', Formato.moneda(elegida.cuotaMensual)),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => alUsarCuota(elegida.cuotaMensual),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  child: Text('Pagar la cuota (${Formato.moneda(elegida.cuotaMensual)})'),
                ),
                const SizedBox(height: 6),
                Text(
                  'Primero se cubren los intereses del mes y el resto baja tu saldo.',
                  style: t.bodySmall?.copyWith(color: AppColors.textoSecundario),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
