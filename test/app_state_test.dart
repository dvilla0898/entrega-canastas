import 'package:entrega_canastas/data/mock_data.dart';
import 'package:entrega_canastas/models/models.dart';
import 'package:entrega_canastas/services/remote_services.dart';
import 'package:entrega_canastas/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  late MemoryEntregaRepository repo;
  late FakeSyncApi sync;
  late RelojFalso reloj;
  late AppState state;
  final sociedad = MockData.sociedades.first;

  setUp(() {
    repo = MemoryEntregaRepository();
    sync = FakeSyncApi();
    reloj = RelojFalso(DateTime(2026, 12, 18, 9, 15, 30));
    state = AppState(
      repositorio: repo,
      personalApi: SimulatedPersonalApi(demora: Duration.zero),
      syncApi: sync,
      reloj: reloj.call,
    );
  });

  Future<void> conCabecera() => state.seleccionarCabecera(2026, sociedad);

  test('ofrece el año actual y los dos anteriores', () {
    expect(state.anios, [2026, 2025, 2024]);
  });

  test('al elegir la cabecera descarga el personal', () async {
    await conCabecera();
    expect(state.tieneCabecera, isTrue);
    expect(state.totalPersonal, MockData.personal(2026, '1000').length);
    expect(state.descarga?.fecha, reloj.ahora);
  });

  test('recuerda la cabecera al volver a abrir la app', () async {
    await conCabecera();
    final nueva = AppState(
      repositorio: repo,
      personalApi: SimulatedPersonalApi(demora: Duration.zero),
      syncApi: sync,
      reloj: reloj.call,
    );
    await nueva.cargar();
    expect(nueva.anio, 2026);
    expect(nueva.sociedad, sociedad);
    expect(nueva.totalPersonal, state.totalPersonal);
  });

  test('muestra el nombre si el documento existe', () async {
    await conCabecera();
    final r = await state.buscar(' 12345678 ', MetodoRegistro.qr);
    expect(r, isA<PersonaEncontrada>());
    final encontrada = r as PersonaEncontrada;
    expect(encontrada.persona.nombre, 'María Fernanda Quispe Rojas');
    expect(encontrada.capturadoEn, reloj.ahora);
  });

  test('avisa si el documento no está en el personal', () async {
    await conCabecera();
    final r = await state.buscar('99999999', MetodoRegistro.manual);
    expect(r, isA<PersonaNoEncontrada>());
  });

  test('una persona de otra sociedad no se encuentra', () async {
    await conCabecera();
    // 11223344 pertenece a la sociedad 2000.
    final r = await state.buscar('11223344', MetodoRegistro.manual);
    expect(r, isA<PersonaNoEncontrada>());
  });

  test('registra con la fecha y hora de la captura', () async {
    await conCabecera();
    final r =
        await state.buscar('12345678', MetodoRegistro.qr) as PersonaEncontrada;
    final capturado = reloj.ahora;
    reloj.avanzar(const Duration(seconds: 20));

    final entrega = await state.registrar(r);

    expect(entrega.fechaHora, capturado);
    expect(entrega.metodo, MetodoRegistro.qr);
    expect(state.totalEntregadas, 1);
    expect(state.totalPendientesEntrega, state.totalPersonal - 1);
    expect(state.pendientesSyncTotal, 1);
  });

  test('no permite registrar dos veces a la misma persona', () async {
    await conCabecera();
    final r =
        await state.buscar('12345678', MetodoRegistro.qr) as PersonaEncontrada;
    await state.registrar(r);

    final segunda = await state.buscar('12345678', MetodoRegistro.manual);
    expect(segunda, isA<EntregaYaRegistrada>());
    expect((segunda as EntregaYaRegistrada).entrega.metodo, MetodoRegistro.qr);

    // Aunque se confirme dos veces la misma búsqueda, no se duplica.
    expect(() => state.registrar(r), throwsA(isA<EntregaDuplicadaException>()));
    expect(state.totalEntregadas, 1);
  });

  test('sincroniza las entregas pendientes', () async {
    await conCabecera();
    for (final doc in ['12345678', '87654321']) {
      final r =
          await state.buscar(doc, MetodoRegistro.manual) as PersonaEncontrada;
      await state.registrar(r);
    }

    final resultado = await state.sincronizar();

    expect(resultado.ok, isTrue);
    expect(resultado.enviadas, 2);
    expect(sync.enviadas, hasLength(2));
    expect(state.pendientesSyncTotal, 0);
    expect(state.sincronizadasCabecera, 2);
    expect(state.ultimaSync, reloj.ahora);
    expect(state.entregas.every((e) => e.sincronizado), isTrue);
  });

  test('si falla la sincronización las entregas siguen pendientes', () async {
    await conCabecera();
    final r = await state.buscar(
      '12345678',
      MetodoRegistro.manual,
    ) as PersonaEncontrada;
    await state.registrar(r);
    sync.fallar = true;

    final resultado = await state.sincronizar();

    expect(resultado.ok, isFalse);
    expect(resultado.error, 'Sin conexión');
    expect(state.pendientesSyncTotal, 1);
    expect(state.ultimaSync, isNull);
  });

  test('actualizar el personal conserva las entregas', () async {
    await conCabecera();
    final r = await state.buscar(
      '12345678',
      MetodoRegistro.manual,
    ) as PersonaEncontrada;
    await state.registrar(r);
    reloj.avanzar(const Duration(hours: 1));

    await state.actualizarPersonal();

    expect(state.descarga?.fecha, reloj.ahora);
    expect(state.totalEntregadas, 1);
  });

  group('MockData', () {
    test('cada sociedad tiene un padrón sin documentos repetidos', () {
      for (final s in MockData.sociedades) {
        final docs = MockData.personal(2026, s.codigo).map((p) => p.documento);
        expect(docs.toSet().length, docs.length, reason: s.codigo);
        expect(docs, isNotEmpty);
      }
    });

    test('es determinista', () {
      final a = MockData.personal(2025, '2000').map((p) => p.documento);
      final b = MockData.personal(2025, '2000').map((p) => p.documento);
      expect(a, b);
    });
  });
}
