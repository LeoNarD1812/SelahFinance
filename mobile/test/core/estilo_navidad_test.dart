import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selah_finance/core/theme/app_colors.dart';
import 'package:selah_finance/core/theme/app_theme.dart';
import 'package:selah_finance/core/widgets/ambiente_navidad.dart';
import 'package:selah_finance/core/widgets/componentes.dart';

void main() {
  testWidgets('PergaminoVersiculo muestra texto y cita sin desbordar en 360dp', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(20),
            child: PergaminoVersiculo(
              texto: 'Honra a Jehová con tus bienes, y con las primicias de todos tus frutos.',
              cita: 'Proverbios 3:9',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Proverbios 3:9'), findsOneWidget);
    expect(find.textContaining('Honra a Jehová'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CoposNieveNavidad y FondoPastelAmbiental animan sin bloquear toques y usan título AppBar grande',
      (tester) async {
    var tocado = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        builder: (_, child) => Stack(
          children: [
            ?child,
            const Positioned.fill(child: CoposNieveNavidad()),
          ],
        ),
        home: FondoPastelAmbiental(
          child: Scaffold(
            appBar: AppBar(title: const Text('Diezmos y ofrendas')),
            body: Center(
              child: Tarjeta(
                color: AppColors.terracotaTinte,
                onTap: () => tocado = true,
                child: const Text('Tocar tarjeta'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(Card), findsOneWidget);

    await tester.tap(find.text('Tocar tarjeta'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tocado, isTrue);

    final estiloTitulo = AppTheme.claro().appBarTheme.titleTextStyle;
    expect(estiloTitulo?.fontWeight, FontWeight.w800);
    expect(estiloTitulo?.fontSize ?? 0, greaterThanOrEqualTo(24));
    expect(tester.takeException(), isNull);
  });
}
