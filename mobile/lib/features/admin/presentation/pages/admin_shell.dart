import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/ambiente_navidad.dart';
import '../../../../core/widgets/barra_navegacion_curva.dart';

/// Pestañas del administrador: Resumen | Usuarios | Iglesias | Integraciones. Sin finanzas.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return FondoPastelAmbiental(
      child: Scaffold(
        extendBody: true,
        body: shell,
        bottomNavigationBar: BarraNavegacionCurva(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            DestinoNavCurva(etiqueta: 'Resumen', icono: TipoIconoNav.resumen),
            DestinoNavCurva(etiqueta: 'Usuarios', icono: TipoIconoNav.usuarios),
            DestinoNavCurva(etiqueta: 'Iglesias', icono: TipoIconoNav.iglesias),
            DestinoNavCurva(etiqueta: 'Integraciones', icono: TipoIconoNav.integraciones),
          ],
        ),
      ),
    );
  }
}
