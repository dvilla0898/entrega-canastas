import 'dart:math';

import '../data/mock_data.dart';
import '../models/models.dart';

/// Origen del padrón de personal (en producción, un servicio web).
abstract class PersonalApi {
  Future<List<Persona>> descargarPersonal(int anio, String sociedad);
}

/// Destino de las entregas registradas en el dispositivo (servicio web).
abstract class SyncApi {
  /// Envía [entregas] y devuelve los ids que el servidor aceptó.
  Future<List<int>> enviarEntregas(List<Entrega> entregas);
}

/// Error de comunicación con el servidor.
class RemoteException implements Exception {
  const RemoteException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Simula la descarga de personal usando [MockData].
class SimulatedPersonalApi implements PersonalApi {
  SimulatedPersonalApi({this.demora = const Duration(milliseconds: 1200)});

  final Duration demora;

  @override
  Future<List<Persona>> descargarPersonal(int anio, String sociedad) async {
    await Future<void>.delayed(demora);
    return MockData.personal(anio, sociedad);
  }
}

/// Simula el envío de entregas a la web: espera [demora] y acepta todo,
/// salvo que [probabilidadFallo] provoque un error de conexión.
class SimulatedSyncApi implements SyncApi {
  SimulatedSyncApi({
    this.demora = const Duration(milliseconds: 1500),
    this.probabilidadFallo = 0,
    Random? random,
  }) : _random = random ?? Random();

  final Duration demora;
  final double probabilidadFallo;
  final Random _random;

  @override
  Future<List<int>> enviarEntregas(List<Entrega> entregas) async {
    await Future<void>.delayed(demora);
    if (probabilidadFallo > 0 && _random.nextDouble() < probabilidadFallo) {
      throw const RemoteException(
        'No se pudo conectar con el servidor. Intenta nuevamente.',
      );
    }
    return [
      for (final e in entregas)
        if (e.id != null) e.id!,
    ];
  }
}
