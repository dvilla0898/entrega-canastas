import '../models/models.dart';

/// Almacenamiento local del dispositivo: padrón de personal descargado,
/// entregas registradas y ajustes.
abstract class EntregaRepository {
  /// Reemplaza el padrón de un año y una sociedad por [personal].
  Future<void> guardarPersonal(
    int anio,
    String sociedad,
    List<Persona> personal,
    DateTime fecha,
  );

  Future<DescargaPersonal?> obtenerDescarga(int anio, String sociedad);

  Future<Persona?> buscarPersona(int anio, String sociedad, String documento);

  Future<Entrega?> buscarEntrega(int anio, String sociedad, String documento);

  /// Guarda la entrega y la devuelve con su id. Lanza
  /// [EntregaDuplicadaException] si la persona ya tiene una entrega en ese
  /// año y esa sociedad.
  Future<Entrega> insertarEntrega(Entrega entrega);

  /// Entregas de un año y una sociedad, las más recientes primero.
  Future<List<Entrega>> listarEntregas(int anio, String sociedad);

  /// Todas las entregas que aún no se enviaron a la web.
  Future<List<Entrega>> listarPendientesSync();

  Future<void> marcarSincronizadas(List<int> ids, DateTime fecha);

  Future<String?> leerAjuste(String clave);

  Future<void> guardarAjuste(String clave, String valor);
}
