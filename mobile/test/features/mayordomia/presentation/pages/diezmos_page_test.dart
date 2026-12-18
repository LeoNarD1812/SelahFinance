import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:selah_finance/core/error/result.dart';
import 'package:selah_finance/core/theme/app_theme.dart';
import 'package:selah_finance/core/usecase/usecase.dart';
import 'package:selah_finance/core/widgets/ambiente_navidad.dart';
import 'package:selah_finance/core/widgets/componentes.dart';
import 'package:selah_finance/features/mayordomia/domain/entities/mayordomia_entities.dart';
import 'package:selah_finance/features/mayordomia/domain/usecases/mayordomia_usecases.dart';
import 'package:selah_finance/features/mayordomia/presentation/cubit/mayordomia_cubits.dart';
import 'package:selah_finance/features/mayordomia/presentation/pages/diezmos_page.dart';

class _MockObtenerDiezmos extends Mock implements ObtenerDiezmos {}

class _MockEntregarMayordomia extends Mock implements EntregarMayordomia {}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    registerFallbackValue(const SinParametros());
  });

  testWidgets('DiezmosPage renderiza tarjeta principal, ofrenda con botón Entregada y pergamino en 360dp',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final obtener = _MockObtenerDiezmos();
    final entregar = _MockEntregarMayordomia();

    const mesActual = ResumenMayordomia(
      periodo: '2026-12',
      diezmoApartado: 450,
      diezmoPendiente: 0,
      ofrendaApartada: 90,
      ofrendaPendiente: 90,
      diezmoAlDia: true,
    );

    when(() => obtener(any())).thenAnswer(
      (_) async => const Exito(
        DiezmosVista(
          mesActual: mesActual,
          historial: [
            ResumenMayordomia(
              periodo: '2026-07',
              diezmoApartado: 300,
              diezmoPendiente: 0,
              ofrendaApartada: 0,
              ofrendaPendiente: 0,
              diezmoAlDia: true,
            ),
            mesActual,
          ],
        ),
      ),
    );

    final cubit = DiezmosCubit(obtener: obtener, entregar: entregar)..cargar();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: FondoPastelAmbiental(
          child: BlocProvider.value(value: cubit, child: const DiezmosPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Diezmos y ofrendas'), findsOneWidget);
    expect(find.text('S/ 450.00'), findsOneWidget);
    expect(find.text('Ofrenda del mes'), findsOneWidget);
    expect(find.text('S/ 90.00'), findsOneWidget);
    expect(find.text('Entregada'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(PergaminoVersiculo),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.byType(PergaminoVersiculo), findsOneWidget);
    expect(find.text('Proverbios 3:9'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
