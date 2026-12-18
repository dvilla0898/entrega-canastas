import 'package:material_ui/material_ui.dart';

import 'entregas_tab.dart';
import 'inicio_tab.dart';
import 'sync_tab.dart';

/// Contenedor con la barra inferior: Inicio, Entregas y Sincronizar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  void _irA(int indice) => setState(() => _indice = indice);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: [
          InicioTab(onVerEntregas: () => _irA(1), onSincronizar: () => _irA(2)),
          const EntregasTab(),
          const SyncTab(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE4E7EB))),
        ),
        child: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: _irA,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.format_list_bulleted_rounded),
              selectedIcon: Icon(Icons.list_alt_rounded),
              label: 'Entregas',
            ),
            NavigationDestination(
              icon: Icon(Icons.cloud_outlined),
              selectedIcon: Icon(Icons.cloud_rounded),
              label: 'Sincronizar',
            ),
          ],
        ),
      ),
    );
  }
}
