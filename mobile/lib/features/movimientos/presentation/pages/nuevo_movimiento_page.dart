import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/bloc/datos_cambiados.dart';
import '../../../../core/utils/entrada.dart';
import '../../../../core/widgets/async_view.dart';
import '../bloc/registro_movimiento_bloc.dart';
import '../widgets/formulario_movimiento.dart';
import '../widgets/tipo_movimiento_ui.dart';

/// Formulario único de captura en ruta independiente (respaldo de navegación directa).
class NuevoMovimientoPage extends StatefulWidget {
  const NuevoMovimientoPage({super.key});

  @override
  State<NuevoMovimientoPage> createState() => _NuevoMovimientoPageState();
}

class _NuevoMovimientoPageState extends State<NuevoMovimientoPage> {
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
      listenWhen: (a, b) => a.guardado != b.guardado || (b.error != null && a.error != b.error),
      listener: (context, state) {
        if (state.guardado != null) {
          avisar(context, 'Movimiento guardado');
          datosCambiados.avisar(context.read<RegistroMovimientoBloc>());
          context.pop(true);
        } else if (state.error != null) {
          avisar(context, state.error!, error: true);
        }
      },
      builder: (context, state) {
        final bloc = context.read<RegistroMovimientoBloc>();
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 62,
            titleSpacing: 0,
            title: Text(
              state.tipo.tituloFormulario,
              style: texto.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: CamposRegistroMovimiento(
              state: state,
              montoController: _monto,
              onUsarCuota: _ponerMonto,
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(20),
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
        );
      },
    );
  }
}
