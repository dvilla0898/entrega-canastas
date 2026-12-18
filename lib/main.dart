import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/sqflite_entrega_repository.dart';
import 'services/remote_services.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repositorio = await SqfliteEntregaRepository.abrir();
  final state = AppState(
    repositorio: repositorio,
    // Servicios simulados: reemplazar por los reales cuando exista la API.
    personalApi: SimulatedPersonalApi(),
    syncApi: SimulatedSyncApi(),
  );
  runApp(EntregaCanastasApp(state: state));
}
