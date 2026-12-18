import 'package:entrega_canastas/app.dart';
import 'package:entrega_canastas/services/remote_services.dart';
import 'package:entrega_canastas/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

void main() {
  late AppState state;
  late FakeSyncApi sync;

  setUp(() {
    sync = FakeSyncApi();
    state = AppState(
      repositorio: MemoryEntregaRepository(),
      personalApi: SimulatedPersonalApi(demora: Duration.zero),
      syncApi: sync,
      reloj: () => DateTime(2026, 12, 18, 10, 5, 42),
    );
  });

  Future<void> abrirApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      EntregaCanastasApp(state: state, duracionSplash: Duration.zero),
    );
    await tester.pumpAndSettle();
  }

  Future<void> elegirCabecera(WidgetTester tester) async {
    expect(find.text('2026'), findsOneWidget);
    await tester.tap(find.text('Agroindustrial Los Andes S.A.C.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descargar y continuar'));
    await tester.pumpAndSettle();
  }

  Future<void> digitar(WidgetTester tester, String documento) async {
    final accion = find.byKey(const Key('accion-manual'));
    await tester.ensureVisible(accion);
    await tester.pumpAndSettle();
    await tester.tap(accion);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo-documento')), documento);
    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();
  }

  Future<void> cerrarSnackBars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('sin cabecera, pide año y sociedad y descarga el personal', (
    tester,
  ) async {
    await abrirApp(tester);

    expect(
      find.text('Elige el año y la sociedad para registrar las entregas'),
      findsOneWidget,
    );
    await elegirCabecera(tester);

    expect(find.text('Entregas'), findsWidgets);
    expect(find.text('2026 · Agroindustrial Los Andes S.A.C.'), findsOneWidget);
    expect(find.textContaining('Personal descargado'), findsOneWidget);
  });

  testWidgets('registra una entrega digitando el documento', (tester) async {
    await abrirApp(tester);
    await elegirCabecera(tester);

    await digitar(tester, '12345678');

    expect(find.text('María Fernanda Quispe Rojas'), findsOneWidget);
    expect(find.text('Digitado el 18/12/2026 10:05:42'), findsOneWidget);

    await tester.tap(find.text('Confirmar entrega'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Entrega registrada'), findsOneWidget);
    final entregadas = find.byKey(const Key('cifra-entregadas'));
    expect(
      find.descendant(of: entregadas, matching: find.text('1')),
      findsOneWidget,
    );
    await cerrarSnackBars(tester);
  });

  testWidgets('no permite registrar dos veces a la misma persona', (
    tester,
  ) async {
    await abrirApp(tester);
    await elegirCabecera(tester);

    await digitar(tester, '87654321');
    await tester.tap(find.text('Confirmar entrega'));
    await tester.pumpAndSettle();
    await cerrarSnackBars(tester);

    await digitar(tester, '87654321');

    expect(find.text('Ya recibió su canasta'), findsOneWidget);
    expect(
      find.textContaining('Registrado el 18/12/2026 10:05:42'),
      findsOneWidget,
    );
    expect(find.text('Confirmar entrega'), findsNothing);
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
    expect(state.totalEntregadas, 1);
  });

  testWidgets('avisa cuando el documento no existe', (tester) async {
    await abrirApp(tester);
    await elegirCabecera(tester);

    await digitar(tester, '99999999');

    expect(find.text('Persona no encontrada'), findsOneWidget);
    expect(find.textContaining('99999999'), findsOneWidget);
    expect(find.text('Confirmar entrega'), findsNothing);
  });

  testWidgets('valida el documento digitado', (tester) async {
    await abrirApp(tester);
    await elegirCabecera(tester);

    await digitar(tester, '123');

    expect(find.text('Debe tener al menos 8 dígitos'), findsOneWidget);
  });

  testWidgets('lista los registrados con fecha y hora y los sincroniza', (
    tester,
  ) async {
    await abrirApp(tester);
    await elegirCabecera(tester);
    await digitar(tester, '12345678');
    await tester.tap(find.text('Confirmar entrega'));
    await tester.pumpAndSettle();
    await cerrarSnackBars(tester);

    await tester.tap(find.text('Entregas').last);
    await tester.pumpAndSettle();
    expect(find.text('Registrados'), findsOneWidget);
    expect(find.text('María Fernanda Quispe Rojas'), findsWidgets);
    expect(find.text('18/12/2026 10:05:42'), findsWidgets);
    expect(find.text('Pendiente'), findsWidgets);

    await tester.tap(find.text('Sincronizar').last);
    await tester.pumpAndSettle();
    final total = find.byKey(const Key('total-pendientes-sync'));
    expect(tester.widget<Text>(total).data, '1');

    await tester.tap(find.text('Sincronizar ahora'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(total).data, '0');
    expect(find.text('1 entregas sincronizadas'), findsOneWidget);
    expect(sync.enviadas.single.documento, '12345678');
    await cerrarSnackBars(tester);
  });
}
