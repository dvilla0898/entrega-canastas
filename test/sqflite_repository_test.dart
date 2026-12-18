import 'package:entrega_canastas/data/sqflite_entrega_repository.dart';
import 'package:entrega_canastas/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late SqfliteEntregaRepository repo;
  final fecha = DateTime(2026, 12, 18, 9, 30, 15);

  setUp(() async {
    repo = await SqfliteEntregaRepository.abrir(
      factory: databaseFactoryFfiNoIsolate,
      ruta: inMemoryDatabasePath,
    );
    await repo.guardarPersonal(2026, '1000', const [
      Persona(documento: '12345678', nombre: 'María Quispe', area: 'RR.HH.'),
      Persona(documento: '87654321', nombre: 'José Huamán', area: 'Planta'),
    ], fecha);
  });

  tearDown(() => repo.cerrar());

  Entrega entrega(String doc, {DateTime? cuando}) => Entrega(
    anio: 2026,
    sociedad: '1000',
    documento: doc,
    nombre: 'Persona $doc',
    area: 'Área',
    fechaHora: cuando ?? fecha,
    metodo: MetodoRegistro.qr,
  );

  test('guarda el personal y la descarga por año y sociedad', () async {
    final descarga = await repo.obtenerDescarga(2026, '1000');
    expect(descarga?.total, 2);
    expect(descarga?.fecha, fecha);
    expect(await repo.obtenerDescarga(2025, '1000'), isNull);

    final persona = await repo.buscarPersona(2026, '1000', '12345678');
    expect(persona?.nombre, 'María Quispe');
    expect(await repo.buscarPersona(2026, '2000', '12345678'), isNull);
  });

  test('volver a descargar reemplaza el padrón', () async {
    await repo.guardarPersonal(2026, '1000', const [
      Persona(documento: '11111111', nombre: 'Nueva', area: 'X'),
    ], fecha);
    expect(await repo.buscarPersona(2026, '1000', '12345678'), isNull);
    expect((await repo.obtenerDescarga(2026, '1000'))?.total, 1);
  });

  test('guarda la entrega con su fecha, hora y método', () async {
    final guardada = await repo.insertarEntrega(entrega('12345678'));
    expect(guardada.id, isNotNull);

    final leida = await repo.buscarEntrega(2026, '1000', '12345678');
    expect(leida?.fechaHora, fecha);
    expect(leida?.metodo, MetodoRegistro.qr);
    expect(leida?.sincronizado, isFalse);
  });

  test('no permite registrar dos veces al mismo documento', () async {
    await repo.insertarEntrega(entrega('12345678'));
    expect(
      () => repo.insertarEntrega(entrega('12345678')),
      throwsA(isA<EntregaDuplicadaException>()),
    );
  });

  test('el mismo documento puede recibir en otro año', () async {
    await repo.insertarEntrega(entrega('12345678'));
    final otroAnio = Entrega(
      anio: 2025,
      sociedad: '1000',
      documento: '12345678',
      nombre: 'María',
      area: '',
      fechaHora: fecha,
      metodo: MetodoRegistro.manual,
    );
    await expectLater(repo.insertarEntrega(otroAnio), completes);
  });

  test('lista las entregas más recientes primero', () async {
    await repo.insertarEntrega(entrega('12345678'));
    await repo.insertarEntrega(
      entrega('87654321', cuando: fecha.add(const Duration(minutes: 5))),
    );
    final lista = await repo.listarEntregas(2026, '1000');
    expect(lista.map((e) => e.documento), ['87654321', '12345678']);
  });

  test('marca las entregas como sincronizadas', () async {
    final a = await repo.insertarEntrega(entrega('12345678'));
    await repo.insertarEntrega(entrega('87654321'));
    final sync = DateTime(2026, 12, 18, 10);

    await repo.marcarSincronizadas([a.id!], sync);

    final pendientes = await repo.listarPendientesSync();
    expect(pendientes.map((e) => e.documento), ['87654321']);
    final leida = await repo.buscarEntrega(2026, '1000', '12345678');
    expect(leida?.sincronizado, isTrue);
    expect(leida?.fechaSync, sync);
  });

  test('guarda y lee ajustes', () async {
    expect(await repo.leerAjuste('x'), isNull);
    await repo.guardarAjuste('x', '1');
    await repo.guardarAjuste('x', '2');
    expect(await repo.leerAjuste('x'), '2');
  });
}
