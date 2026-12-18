import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selah_finance/core/theme/app_theme.dart';
import 'package:selah_finance/core/widgets/barra_navegacion_curva.dart';

void main() {
  const destinos = [
    DestinoNavCurva(etiqueta: 'Inicio', icono: TipoIconoNav.inicio),
    DestinoNavCurva(etiqueta: 'Movimientos', icono: TipoIconoNav.movimientos),
    DestinoNavCurva(etiqueta: 'Diezmos', icono: TipoIconoNav.diezmos),
    DestinoNavCurva(etiqueta: 'Metas', icono: TipoIconoNav.metas),
    DestinoNavCurva(etiqueta: 'Reportes', icono: TipoIconoNav.reportes),
  ];

  testWidgets('renderiza los 5 destinos sin overflow en 360dp y responde al toque', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var actual = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: BarraNavegacionCurva(
              selectedIndex: actual,
              onDestinationSelected: (i) => setState(() => actual = i),
              destinations: destinos,
            ),
          ),
        ),
      ),
    );

    for (final d in destinos) {
      expect(find.text(d.etiqueta), findsOneWidget);
    }

    await tester.tap(find.text('Movimientos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(actual, 1);

    await tester.tap(find.text('Reportes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(actual, 4);
  });

  testWidgets('renderiza correctamente la barra de admin con 4 destinos', (tester) async {
    const adminDestinos = [
      DestinoNavCurva(etiqueta: 'Resumen', icono: TipoIconoNav.resumen),
      DestinoNavCurva(etiqueta: 'Usuarios', icono: TipoIconoNav.usuarios),
      DestinoNavCurva(etiqueta: 'Iglesias', icono: TipoIconoNav.iglesias),
      DestinoNavCurva(etiqueta: 'Integraciones', icono: TipoIconoNav.integraciones),
    ];

    var actual = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: BarraNavegacionCurva(
              selectedIndex: actual,
              onDestinationSelected: (i) => setState(() => actual = i),
              destinations: adminDestinos,
            ),
          ),
        ),
      ),
    );

    for (final d in adminDestinos) {
      expect(find.text(d.etiqueta), findsOneWidget);
    }

    await tester.tap(find.text('Iglesias'));
    await tester.pumpAndSettle();
    expect(actual, 2);
  });

  testWidgets('con extendBody: true el FAB anidado queda sobre la barra curva y sin taparla', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: Scaffold(
          extendBody: true,
          body: Builder(
            builder: (context) => Scaffold(
              body: const SizedBox.expand(),
              floatingActionButton: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                child: FloatingActionButton(
                  onPressed: () {},
                  child: const Icon(Icons.add_rounded),
                ),
              ),
            ),
          ),
          bottomNavigationBar: BarraNavegacionCurva(
            selectedIndex: 1,
            onDestinationSelected: (_) {},
            destinations: destinos,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fabRect = tester.getRect(find.byType(FloatingActionButton));
    final navRect = tester.getRect(find.byType(BarraNavegacionCurva));
    expect(fabRect.bottom, lessThanOrEqualTo(navRect.top));
  });
}
