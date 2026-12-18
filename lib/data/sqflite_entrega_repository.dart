import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import 'entrega_repository.dart';

/// [EntregaRepository] guardado en SQLite en el dispositivo.
class SqfliteEntregaRepository implements EntregaRepository {
  SqfliteEntregaRepository._(this._db);

  final Database _db;

  static const _version = 1;

  /// Abre (o crea) la base local. En tests se puede pasar otra [factory] y
  /// `inMemoryDatabasePath` como [ruta].
  static Future<SqfliteEntregaRepository> abrir({
    DatabaseFactory? factory,
    String? ruta,
  }) async {
    final f = factory ?? databaseFactory;
    final path = ruta ?? p.join(await f.getDatabasesPath(), 'canastas.db');
    final db = await f.openDatabase(
      path,
      options: OpenDatabaseOptions(version: _version, onCreate: _crear),
    );
    return SqfliteEntregaRepository._(db);
  }

  static Future<void> _crear(Database db, int version) async {
    final batch = db.batch()
      ..execute('''
        CREATE TABLE personal (
          anio INTEGER NOT NULL,
          sociedad TEXT NOT NULL,
          documento TEXT NOT NULL,
          nombre TEXT NOT NULL,
          area TEXT NOT NULL,
          PRIMARY KEY (anio, sociedad, documento)
        )''')
      ..execute('''
        CREATE TABLE descargas (
          anio INTEGER NOT NULL,
          sociedad TEXT NOT NULL,
          fecha TEXT NOT NULL,
          total INTEGER NOT NULL,
          PRIMARY KEY (anio, sociedad)
        )''')
      ..execute('''
        CREATE TABLE entregas (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          anio INTEGER NOT NULL,
          sociedad TEXT NOT NULL,
          documento TEXT NOT NULL,
          nombre TEXT NOT NULL,
          area TEXT NOT NULL,
          fecha_hora TEXT NOT NULL,
          metodo TEXT NOT NULL,
          sincronizado INTEGER NOT NULL DEFAULT 0,
          fecha_sync TEXT,
          UNIQUE (anio, sociedad, documento)
        )''')
      ..execute('CREATE INDEX idx_entregas_sync ON entregas (sincronizado)')
      ..execute('''
        CREATE TABLE ajustes (
          clave TEXT PRIMARY KEY,
          valor TEXT NOT NULL
        )''');
    await batch.commit(noResult: true);
  }

  Future<void> cerrar() => _db.close();

  @override
  Future<void> guardarPersonal(
    int anio,
    String sociedad,
    List<Persona> personal,
    DateTime fecha,
  ) async {
    await _db.transaction((txn) async {
      await txn.delete(
        'personal',
        where: 'anio = ? AND sociedad = ?',
        whereArgs: [anio, sociedad],
      );
      final batch = txn.batch();
      for (final persona in personal) {
        batch.insert('personal', {
          'anio': anio,
          'sociedad': sociedad,
          'documento': normalizarDocumento(persona.documento),
          'nombre': persona.nombre,
          'area': persona.area,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      batch.insert('descargas', {
        'anio': anio,
        'sociedad': sociedad,
        'fecha': fecha.toIso8601String(),
        'total': personal.length,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<DescargaPersonal?> obtenerDescarga(int anio, String sociedad) async {
    final filas = await _db.query(
      'descargas',
      where: 'anio = ? AND sociedad = ?',
      whereArgs: [anio, sociedad],
    );
    if (filas.isEmpty) return null;
    final f = filas.first;
    return DescargaPersonal(
      anio: f['anio'] as int,
      sociedad: f['sociedad'] as String,
      fecha: DateTime.parse(f['fecha'] as String),
      total: f['total'] as int,
    );
  }

  @override
  Future<Persona?> buscarPersona(
    int anio,
    String sociedad,
    String documento,
  ) async {
    final filas = await _db.query(
      'personal',
      where: 'anio = ? AND sociedad = ? AND documento = ?',
      whereArgs: [anio, sociedad, documento],
    );
    if (filas.isEmpty) return null;
    final f = filas.first;
    return Persona(
      documento: f['documento'] as String,
      nombre: f['nombre'] as String,
      area: f['area'] as String,
    );
  }

  @override
  Future<Entrega?> buscarEntrega(
    int anio,
    String sociedad,
    String documento,
  ) async {
    final filas = await _db.query(
      'entregas',
      where: 'anio = ? AND sociedad = ? AND documento = ?',
      whereArgs: [anio, sociedad, documento],
    );
    return filas.isEmpty ? null : Entrega.fromMap(filas.first);
  }

  @override
  Future<Entrega> insertarEntrega(Entrega entrega) async {
    try {
      final id = await _db.insert(
        'entregas',
        entrega.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return entrega.copyWith(id: id);
    } on DatabaseException catch (e) {
      if (!e.isUniqueConstraintError()) rethrow;
      final existente = await buscarEntrega(
        entrega.anio,
        entrega.sociedad,
        entrega.documento,
      );
      throw EntregaDuplicadaException(existente ?? entrega);
    }
  }

  @override
  Future<List<Entrega>> listarEntregas(int anio, String sociedad) async {
    final filas = await _db.query(
      'entregas',
      where: 'anio = ? AND sociedad = ?',
      whereArgs: [anio, sociedad],
      orderBy: 'fecha_hora DESC, id DESC',
    );
    return filas.map(Entrega.fromMap).toList();
  }

  @override
  Future<List<Entrega>> listarPendientesSync() async {
    final filas = await _db.query(
      'entregas',
      where: 'sincronizado = 0',
      orderBy: 'fecha_hora ASC, id ASC',
    );
    return filas.map(Entrega.fromMap).toList();
  }

  @override
  Future<void> marcarSincronizadas(List<int> ids, DateTime fecha) async {
    if (ids.isEmpty) return;
    final marcas = List.filled(ids.length, '?').join(', ');
    await _db.rawUpdate(
      'UPDATE entregas SET sincronizado = 1, fecha_sync = ? '
      'WHERE id IN ($marcas)',
      [fecha.toIso8601String(), ...ids],
    );
  }

  @override
  Future<String?> leerAjuste(String clave) async {
    final filas = await _db.query(
      'ajustes',
      where: 'clave = ?',
      whereArgs: [clave],
    );
    return filas.isEmpty ? null : filas.first['valor'] as String;
  }

  @override
  Future<void> guardarAjuste(String clave, String valor) async {
    await _db.insert('ajustes', {
      'clave': clave,
      'valor': valor,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
