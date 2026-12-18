import 'package:flutter/foundation.dart';

import '../data/entrega_repository.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/remote_services.dart';

/// Resultado de buscar un documento escaneado o digitado.
sealed class ResultadoBusqueda {
  const ResultadoBusqueda(this.documento);

  final String documento;
}

/// El documento no está en el padrón descargado.
class PersonaNoEncontrada extends ResultadoBusqueda {
  const PersonaNoEncontrada(super.documento);
}

/// La persona ya recibió su canasta en este año y esta sociedad.
class EntregaYaRegistrada extends ResultadoBusqueda {
  EntregaYaRegistrada(this.entrega) : super(entrega.documento);

  final Entrega entrega;
}

/// La persona existe y puede recibir su canasta.
class PersonaEncontrada extends ResultadoBusqueda {
  PersonaEncontrada({
    required this.persona,
    required this.capturadoEn,
    required this.metodo,
  }) : super(persona.documento);

  final Persona persona;

  /// Momento en que se escaneó o digitó el documento.
  final DateTime capturadoEn;
  final MetodoRegistro metodo;
}

/// Resultado de una sincronización con la web.
class ResultadoSync {
  const ResultadoSync({required this.enviadas, this.error});

  final int enviadas;
  final String? error;

  bool get ok => error == null;
}

/// Estado de la app: cabecera (año y sociedad), padrón, entregas y
/// sincronización.
class AppState extends ChangeNotifier {
  AppState({
    required EntregaRepository repositorio,
    required PersonalApi personalApi,
    required SyncApi syncApi,
    DateTime Function()? reloj,
    List<Sociedad> sociedades = MockData.sociedades,
  }) : _repo = repositorio,
       _servicioPersonal = personalApi,
       _servicioSync = syncApi,
       _reloj = reloj ?? DateTime.now,
       sociedades = List.unmodifiable(sociedades);

  final EntregaRepository _repo;
  final PersonalApi _servicioPersonal;
  final SyncApi _servicioSync;
  final DateTime Function() _reloj;

  final List<Sociedad> sociedades;

  static const _claveAnio = 'cabecera.anio';
  static const _claveSociedad = 'cabecera.sociedad';
  static const _claveUltimaSync = 'sync.ultima';

  int? _anio;
  Sociedad? _sociedad;
  DescargaPersonal? _descarga;
  List<Entrega> _entregas = const [];
  int _pendientesSyncTotal = 0;
  DateTime? _ultimaSync;
  bool _descargando = false;
  bool _sincronizando = false;

  /// Año actual y los dos anteriores.
  List<int> get anios {
    final actual = _reloj().year;
    return [actual, actual - 1, actual - 2];
  }

  int? get anio => _anio;
  Sociedad? get sociedad => _sociedad;
  bool get tieneCabecera => _anio != null && _sociedad != null;
  DescargaPersonal? get descarga => _descarga;
  int get totalPersonal => _descarga?.total ?? 0;
  List<Entrega> get entregas => _entregas;
  int get totalEntregadas => _entregas.length;
  int get totalPendientesEntrega =>
      (totalPersonal - totalEntregadas).clamp(0, totalPersonal);
  int get sincronizadasCabecera =>
      _entregas.where((e) => e.sincronizado).length;
  int get pendientesSyncCabecera => totalEntregadas - sincronizadasCabecera;

  /// Entregas por sincronizar de todas las cabeceras.
  int get pendientesSyncTotal => _pendientesSyncTotal;
  DateTime? get ultimaSync => _ultimaSync;
  bool get descargando => _descargando;
  bool get sincronizando => _sincronizando;

  int get entregadasHoy {
    final hoy = _reloj();
    return _entregas
        .where(
          (e) =>
              e.fechaHora.year == hoy.year &&
              e.fechaHora.month == hoy.month &&
              e.fechaHora.day == hoy.day,
        )
        .length;
  }

  /// Recupera la última cabecera usada.
  Future<void> cargar() async {
    final anio = int.tryParse(await _repo.leerAjuste(_claveAnio) ?? '');
    final codigo = await _repo.leerAjuste(_claveSociedad);
    final ultima = await _repo.leerAjuste(_claveUltimaSync);
    _ultimaSync = ultima == null ? null : DateTime.tryParse(ultima);
    final sociedad = sociedades.where((s) => s.codigo == codigo).firstOrNull;
    if (anio != null && sociedad != null) {
      _anio = anio;
      _sociedad = sociedad;
      _descarga = await _repo.obtenerDescarga(anio, sociedad.codigo);
    }
    await _refrescar();
  }

  /// Indica si ya se descargó el personal de esa cabecera.
  Future<DescargaPersonal?> descargaDe(int anio, Sociedad sociedad) =>
      _repo.obtenerDescarga(anio, sociedad.codigo);

  /// Fija la cabecera. Descarga el personal si aún no está en el dispositivo
  /// o si [forzarDescarga] es true.
  Future<void> seleccionarCabecera(
    int anio,
    Sociedad sociedad, {
    bool forzarDescarga = false,
  }) async {
    var descarga = await _repo.obtenerDescarga(anio, sociedad.codigo);
    if (descarga == null || forzarDescarga) {
      descarga = await _descargar(anio, sociedad);
    }
    _anio = anio;
    _sociedad = sociedad;
    _descarga = descarga;
    await _repo.guardarAjuste(_claveAnio, '$anio');
    await _repo.guardarAjuste(_claveSociedad, sociedad.codigo);
    await _refrescar();
  }

  /// Vuelve a descargar el personal de la cabecera actual.
  Future<void> actualizarPersonal() async {
    final anio = _anio;
    final sociedad = _sociedad;
    if (anio == null || sociedad == null) return;
    await seleccionarCabecera(anio, sociedad, forzarDescarga: true);
  }

  Future<DescargaPersonal> _descargar(int anio, Sociedad sociedad) async {
    _descargando = true;
    notifyListeners();
    try {
      final personal = await _servicioPersonal.descargarPersonal(
        anio,
        sociedad.codigo,
      );
      final fecha = _reloj();
      await _repo.guardarPersonal(anio, sociedad.codigo, personal, fecha);
      return DescargaPersonal(
        anio: anio,
        sociedad: sociedad.codigo,
        fecha: fecha,
        total: personal.length,
      );
    } finally {
      _descargando = false;
      notifyListeners();
    }
  }

  /// Busca a la persona por documento en el padrón local y revisa si ya
  /// recibió su canasta.
  Future<ResultadoBusqueda> buscar(
    String documento,
    MetodoRegistro metodo,
  ) async {
    final anio = _anio;
    final sociedad = _sociedad;
    if (anio == null || sociedad == null) {
      throw StateError('Selecciona el año y la sociedad primero.');
    }
    final capturadoEn = _reloj();
    final doc = normalizarDocumento(documento);

    final existente = await _repo.buscarEntrega(anio, sociedad.codigo, doc);
    if (existente != null) return EntregaYaRegistrada(existente);

    final persona = await _repo.buscarPersona(anio, sociedad.codigo, doc);
    if (persona == null) return PersonaNoEncontrada(doc);

    return PersonaEncontrada(
      persona: persona,
      capturadoEn: capturadoEn,
      metodo: metodo,
    );
  }

  /// Registra la entrega de una persona encontrada. Lanza
  /// [EntregaDuplicadaException] si ya estaba registrada.
  Future<Entrega> registrar(PersonaEncontrada encontrada) async {
    final anio = _anio!;
    final sociedad = _sociedad!;
    final entrega = await _repo.insertarEntrega(
      Entrega(
        anio: anio,
        sociedad: sociedad.codigo,
        documento: encontrada.persona.documento,
        nombre: encontrada.persona.nombre,
        area: encontrada.persona.area,
        fechaHora: encontrada.capturadoEn,
        metodo: encontrada.metodo,
      ),
    );
    await _refrescar();
    return entrega;
  }

  /// Envía a la web todas las entregas pendientes del dispositivo.
  Future<ResultadoSync> sincronizar() async {
    if (_sincronizando) return const ResultadoSync(enviadas: 0);
    _sincronizando = true;
    notifyListeners();
    try {
      final pendientes = await _repo.listarPendientesSync();
      if (pendientes.isEmpty) return const ResultadoSync(enviadas: 0);
      final aceptadas = await _servicioSync.enviarEntregas(pendientes);
      final fecha = _reloj();
      await _repo.marcarSincronizadas(aceptadas, fecha);
      _ultimaSync = fecha;
      await _repo.guardarAjuste(_claveUltimaSync, fecha.toIso8601String());
      return ResultadoSync(enviadas: aceptadas.length);
    } on RemoteException catch (e) {
      return ResultadoSync(enviadas: 0, error: e.mensaje);
    } finally {
      _sincronizando = false;
      await _refrescar();
    }
  }

  Future<void> _refrescar() async {
    final anio = _anio;
    final sociedad = _sociedad;
    _entregas = anio == null || sociedad == null
        ? const []
        : await _repo.listarEntregas(anio, sociedad.codigo);
    _pendientesSyncTotal = (await _repo.listarPendientesSync()).length;
    notifyListeners();
  }
}
