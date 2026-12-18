import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:selah_finance/core/error/failures.dart';
import 'package:selah_finance/core/error/result.dart';
import 'package:selah_finance/core/theme/app_theme.dart';
import 'package:selah_finance/core/usecase/usecase.dart';
import 'package:selah_finance/features/categorias/domain/entities/categorias_entities.dart';
import 'package:selah_finance/features/categorias/domain/usecases/categorias_usecases.dart';
import 'package:selah_finance/features/mayordomia/domain/entities/desglose_ingreso.dart';
import 'package:selah_finance/features/mayordomia/domain/usecases/simular_desglose.dart';
import 'package:selah_finance/features/metas/domain/usecases/metas_usecases.dart';
import 'package:selah_finance/features/movimientos/domain/entities/movimiento.dart';
import 'package:selah_finance/features/movimientos/domain/entities/tipo_movimiento.dart';
import 'package:selah_finance/features/movimientos/domain/usecases/eliminar_movimiento.dart';
import 'package:selah_finance/features/movimientos/domain/usecases/obtener_movimientos.dart';
import 'package:selah_finance/features/movimientos/domain/usecases/registrar_movimiento.dart';
import 'package:selah_finance/features/movimientos/presentation/bloc/movimientos_bloc.dart';
import 'package:selah_finance/features/movimientos/presentation/bloc/registro_movimiento_bloc.dart';
import 'package:selah_finance/features/movimientos/presentation/pages/movimientos_page.dart';
import 'package:selah_finance/features/reportes/domain/usecases/reportes_usecases.dart';

class _MockObtenerMovimientos extends Mock implements ObtenerMovimientos {}

class _MockEliminarMovimiento extends Mock implements EliminarMovimiento {}

class _MockRegistrarMovimiento extends Mock implements RegistrarMovimiento {}

class _MockSimularDesglose extends Mock implements SimularDesglose {}

class _MockObtenerCategorias extends Mock implements ObtenerCategorias {}

class _MockObtenerMetas extends Mock implements ObtenerMetas {}

class _MockObtenerDeudas extends Mock implements ObtenerDeudas {}

class _MockObtenerReporteFinanciero extends Mock implements ObtenerReporteFinanciero {}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    registerFallbackValue(const FiltroMovimientos());
    registerFallbackValue(const SinParametros());
    registerFallbackValue(NuevoMovimiento(tipo: TipoMovimiento.ingreso, monto: 1, fecha: DateTime(2026, 12, 18)));
  });

  testWidgets('agrupa movimientos por fecha en tarjetas blancas con divisor y filtros en 4 pills', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final obtener = _MockObtenerMovimientos();
    final eliminar = _MockEliminarMovimiento();
    when(() => obtener(any())).thenAnswer(
      (_) async => Exito(
        PaginaMovimientos(
          items: [
            Movimiento(
              id: '1',
              tipo: TipoMovimiento.gasto,
              monto: 230,
              fecha: DateTime(2026, 12, 12),
              descripcion: 'Compras de la semana',
            ),
            Movimiento(
              id: '2',
              tipo: TipoMovimiento.gasto,
              monto: 250,
              fecha: DateTime(2026, 12, 12),
              descripcion: 'Mantenimiento del auto',
            ),
            Movimiento(
              id: '3',
              tipo: TipoMovimiento.pagoDeuda,
              monto: 300,
              fecha: DateTime(2026, 12, 10),
              descripcion: 'Cuota de la tarjeta',
            ),
          ],
          pagina: 0,
          totalPaginas: 1,
        ),
      ),
    );

    final bloc = MovimientosBloc(obtener, eliminar)..add(const MovimientosSolicitados());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: BlocProvider.value(value: bloc, child: const MovimientosPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Título y filtros principales en pantalla sin corte
    expect(find.text('Movimientos'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('Ingresos'), findsOneWidget);
    expect(find.text('Gastos'), findsOneWidget);
    expect(find.text('Más'), findsOneWidget);

    // 2 tarjetas (una para 12 DIC con 2 items y 1 divisor; otra para 10 DIC con 1 item)
    expect(find.byType(Card), findsNWidgets(2));
    expect(find.byType(Divider), findsOneWidget);

    // Al abrir "Más" muestra los filtros secundarios y selecciona Diezmos
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('Diezmo')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Ofrenda')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Pago de deuda')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Aporte a meta')), findsOneWidget);

    await tester.tap(find.descendant(of: sheet, matching: find.text('Diezmo')));
    await tester.pumpAndSettle();

    expect(find.text('Diezmos'), findsOneWidget);
    verify(() => obtener(const FiltroMovimientos(tipo: TipoMovimiento.diezmo))).called(1);
  });

  testWidgets('al presionar + muestra las 4 opciones arriba del botón y abre modal de registro con título grande',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final obtener = _MockObtenerMovimientos();
    final eliminar = _MockEliminarMovimiento();
    final registrar = _MockRegistrarMovimiento();
    final simular = _MockSimularDesglose();
    final categorias = _MockObtenerCategorias();
    final metas = _MockObtenerMetas();
    final deudas = _MockObtenerDeudas();
    final presupuesto = _MockObtenerReporteFinanciero();

    when(() => obtener(any())).thenAnswer(
      (_) async => const Exito(PaginaMovimientos(items: [], pagina: 0, totalPaginas: 1)),
    );
    when(() => simular(any())).thenAnswer(
      (_) async => const Exito(
        DesgloseIngreso(
          ingreso: 200,
          pctDiezmo: 10,
          diezmo: 20,
          pctOfrenda: 0,
          ofrenda: 0,
          disponible: 180,
        ),
      ),
    );
    when(() => registrar(any())).thenAnswer(
      (_) async => Exito(
        Movimiento(
          id: 'nuevo-1',
          tipo: TipoMovimiento.ingreso,
          monto: 200,
          fecha: DateTime(2026, 12, 18),
        ),
      ),
    );

    final bloc = MovimientosBloc(obtener, eliminar)..add(const MovimientosSolicitados());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        home: BlocProvider.value(
          value: bloc,
          child: MovimientosPage(
            crearRegistroBloc: (tipo, preseleccion) => RegistroMovimientoBloc(
              tipo: tipo,
              preseleccion: preseleccion,
              registrarMovimiento: registrar,
              simularDesglose: simular,
              obtenerCategorias: categorias,
              obtenerMetas: metas,
              obtenerDeudas: deudas,
              obtenerPresupuesto: presupuesto,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fabFinder = find.byType(FloatingActionButton);
    expect(fabFinder, findsOneWidget);
    final fabCenter = tester.getCenter(fabFinder);

    // Toca el botón +: NO debe abrir un BottomSheet y sí mostrar las 4 opciones encima del +
    await tester.tap(fabFinder);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    for (final etiqueta in ['Ingreso', 'Gasto', 'Pago de deuda', 'Aporte a meta']) {
      final optionFinder = find.text(etiqueta);
      expect(optionFinder, findsOneWidget);
      expect(tester.getCenter(optionFinder).dy, lessThan(fabCenter.dy));
    }

    // Al elegir "Ingreso" se cierra el menú flotante y se abre el modal centrado
    await tester.tap(find.text('Ingreso'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Pago de deuda'), findsNothing);

    final tituloModal = tester.widget<Text>(find.descendant(of: find.byType(Dialog), matching: find.text('Nuevo ingreso')));
    expect(tituloModal.style?.fontWeight, FontWeight.w800);
    expect(tituloModal.style?.fontSize ?? 0, greaterThanOrEqualTo(24));

    // Llena monto dentro del modal, espera el debounce y guarda
    await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)).first, '200');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Primero lo de Dios'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Guardar')));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Movimiento guardado'), findsOneWidget);
    verify(() => registrar(any())).called(1);
    verify(() => obtener(const FiltroMovimientos())).called(2);
  });

  testWidgets('tocar fuera del menú flotante cierra las 4 opciones y el modal de gasto soporta teclado sin desbordar',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetViewInsets);

    final obtener = _MockObtenerMovimientos();
    final eliminar = _MockEliminarMovimiento();
    final registrar = _MockRegistrarMovimiento();
    final simular = _MockSimularDesglose();
    final categorias = _MockObtenerCategorias();
    final metas = _MockObtenerMetas();
    final deudas = _MockObtenerDeudas();
    final presupuesto = _MockObtenerReporteFinanciero();

    when(() => obtener(any())).thenAnswer(
      (_) async => const Exito(PaginaMovimientos(items: [], pagina: 0, totalPaginas: 1)),
    );
    when(() => categorias(any())).thenAnswer(
      (_) async => const Exito([
        CategoriaGasto(id: 'c1', nombre: 'Vivienda', presupuestoMensual: 800, color: '#3B669C'),
        CategoriaGasto(id: 'c2', nombre: 'Alimentación', presupuestoMensual: 600, color: '#8A7E1C'),
      ]),
    );
    when(() => presupuesto(any())).thenAnswer((_) async => const Fallo(ConexionFailure()));

    final bloc = MovimientosBloc(obtener, eliminar)..add(const MovimientosSolicitados());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(),
        locale: const Locale('es', 'PE'),
        supportedLocales: const [Locale('es', 'PE'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: BlocProvider.value(
          value: bloc,
          child: MovimientosPage(
            crearRegistroBloc: (tipo, preseleccion) => RegistroMovimientoBloc(
              tipo: tipo,
              preseleccion: preseleccion,
              registrarMovimiento: registrar,
              simularDesglose: simular,
              obtenerCategorias: categorias,
              obtenerMetas: metas,
              obtenerDeudas: deudas,
              obtenerPresupuesto: presupuesto,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Abre menú flotante sobre + y lo cierra tocando fuera (encabezado)
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Gasto'), findsOneWidget);

    await tester.tapAt(const Offset(40, 120));
    await tester.pumpAndSettle();
    expect(find.text('Aporte a meta'), findsNothing);

    // Reabre y elige Gasto con teclado simulado (320px) + barra de notificaciones (40px)
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gasto'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.descendant(of: find.byType(Dialog), matching: find.text('Nuevo gasto')), findsOneWidget);
    final tarjetaModal = find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first;
    expect(tester.getTopLeft(tarjetaModal).dy, greaterThanOrEqualTo(50));
    expect(tester.takeException(), isNull);

    // Quita el teclado para acceder a la fecha y verifica que abre la rueda de fecha (CupertinoDatePicker)
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    final fechaFinder = find.descendant(of: find.byType(Dialog), matching: find.text('Fecha'));
    await tester.ensureVisible(fechaFinder);
    await tester.tap(fechaFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(find.byType(CalendarDatePicker), findsNothing);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNothing);
  });
}
