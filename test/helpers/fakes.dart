import 'package:entrega_canastas/data/entrega_repository.dart';
import 'package:entrega_canastas/models/models.dart';
import 'package:entrega_canastas/services/remote_services.dart';

/// Repositorio en memoria para pruebas de widgets (sin SQLite).
class MemoryEntregaRepository implements EntregaRepository {
  final _personal = <String, Map<String, Persona>>{};
  final _descargas = <String, DescargaPersonal>{};
  final _entregas = <Entrega>[];
  final _ajustes = <String, String>{};
  var _siguienteId = 1;

  String _clave(int anio, String sociedad) => '$anio|$sociedad';

  @override
  Future<void> guardarPersonal(
    int anio,
    String sociedad,
    List<Persona> personal,
    DateTime fecha,
  ) async {
    _personal[_clave(anio, sociedad)] = {
      for (final p in personal) normalizarDocumento(p.documento): p,
    };
    _descargas[_clave(anio, sociedad)] = DescargaPersonal(
      anio: anio,
      sociedad: sociedad,
      fecha: fecha,
      total: personal.length,
    );
  }

  @override
  Future<DescargaPersonal?> obtenerDescarga(int anio, String sociedad) async =>
      _descargas[_clave(anio, sociedad)];

  @override
  Future<Persona?> buscarPersona(
    int anio,
    String sociedad,
    String documento,
  ) async => _personal[_clave(anio, sociedad)]?[documento];

  @override
  Future<Entrega?> buscarEntrega(
    int anio,
    String sociedad,
    String documento,
  ) async => _entregas
      .where(
        (e) =>
            e.anio == anio &&
            e.sociedad == sociedad &&
            e.documento == documento,
      )
      .firstOrNull;

  @override
  Future<Entrega> insertarEntrega(Entrega entrega) async {
    final existente = await buscarEntrega(
      entrega.anio,
      entrega.sociedad,
      entrega.documento,
    );
    if (existente != null) throw EntregaDuplicadaException(existente);
    final guardada = entrega.copyWith(id: _siguienteId++);
    _entregas.add(guardada);
    return guardada;
  }

  @override
  Future<List<Entrega>> listarEntregas(int anio, String sociedad) async =>
      _entregas.where((e) => e.anio == anio && e.sociedad == sociedad).toList()
        ..sort((a, b) => b.fechaHora.compareTo(a.fechaHora));

  @override
  Future<List<Entrega>> listarPendientesSync() async =>
      _entregas.where((e) => !e.sincronizado).toList();

  @override
  Future<void> marcarSincronizadas(List<int> ids, DateTime fecha) async {
    for (var i = 0; i < _entregas.length; i++) {
      if (ids.contains(_entregas[i].id)) {
        _entregas[i] = _entregas[i].copyWith(
          sincronizado: true,
          fechaSync: fecha,
        );
      }
    }
  }

  @override
  Future<String?> leerAjuste(String clave) async => _ajustes[clave];

  @override
  Future<void> guardarAjuste(String clave, String valor) async =>
      _ajustes[clave] = valor;
}

/// Servicio de sincronización controlable desde la prueba.
class FakeSyncApi implements SyncApi {
  bool fallar = false;
  final enviadas = <Entrega>[];

  @override
  Future<List<int>> enviarEntregas(List<Entrega> entregas) async {
    if (fallar) throw const RemoteException('Sin conexión');
    enviadas.addAll(entregas);
    return [for (final e in entregas) e.id!];
  }
}

/// Reloj de prueba que se puede adelantar.
class RelojFalso {
  RelojFalso(this.ahora);

  DateTime ahora;

  DateTime call() => ahora;

  void avanzar(Duration d) => ahora = ahora.add(d);
}
