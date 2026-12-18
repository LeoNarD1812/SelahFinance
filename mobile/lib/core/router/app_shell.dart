import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/ambiente_navidad.dart';
import '../widgets/barra_navegacion_curva.dart';

/// Barra curva inferior: Inicio | Movimientos | Diezmos | Metas | Reportes.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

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
            DestinoNavCurva(etiqueta: 'Inicio', icono: TipoIconoNav.inicio),
            DestinoNavCurva(etiqueta: 'Movimientos', icono: TipoIconoNav.movimientos),
            DestinoNavCurva(etiqueta: 'Diezmos', icono: TipoIconoNav.diezmos),
            DestinoNavCurva(etiqueta: 'Metas', icono: TipoIconoNav.metas),
            DestinoNavCurva(etiqueta: 'Reportes', icono: TipoIconoNav.reportes),
          ],
        ),
      ),
    );
  }
}
