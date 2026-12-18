import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';
import '../widgets/entrega_tile.dart';

enum _Filtro { todos, pendientes, sincronizados }

/// Listado de personas registradas con fecha y hora de la entrega.
class EntregasTab extends StatefulWidget {
  const EntregasTab({super.key});

  @override
  State<EntregasTab> createState() => _EntregasTabState();
}

class _EntregasTabState extends State<EntregasTab> {
  final _busqueda = TextEditingController();
  _Filtro _filtro = _Filtro.todos;

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  List<Entrega> _filtrar(List<Entrega> entregas) {
    final q = _busqueda.text.trim().toLowerCase();
    return entregas.where((e) {
      final pasaFiltro = switch (_filtro) {
        _Filtro.todos => true,
        _Filtro.pendientes => !e.sincronizado,
        _Filtro.sincronizados => e.sincronizado,
      };
      if (!pasaFiltro) return false;
      if (q.isEmpty) return true;
      return e.nombre.toLowerCase().contains(q) || e.documento.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lista = _filtrar(state.entregas);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            sliver: SliverList.list(
              children: [
                Text(
                  'Registrados',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${state.totalEntregadas} de ${state.totalPersonal} '
                  'personas · ${state.anio} · ${state.sociedad?.codigo ?? ''}',
                  style: const TextStyle(fontSize: 17),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _busqueda,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o documento',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _busqueda.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() => _busqueda.clear()),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in _Filtro.values)
                      ChoiceChip(
                        label: Text(switch (f) {
                          _Filtro.todos => 'Todos',
                          _Filtro.pendientes => 'Por sincronizar',
                          _Filtro.sincronizados => 'Sincronizados',
                        }),
                        selected: _filtro == f,
                        showCheckmark: false,
                        selectedColor: AppColors.menta,
                        side: BorderSide(
                          color: _filtro == f
                              ? AppColors.mentaBorde
                              : AppColors.borde,
                          width: 1.5,
                        ),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.texto,
                        ),
                        shape: const StadiumBorder(),
                        onSelected: (_) => setState(() => _filtro = f),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          if (lista.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const IconoCirculo(icono: Icons.inbox_outlined, size: 72),
                    const SizedBox(height: 12),
                    Text(
                      state.entregas.isEmpty
                          ? 'Aún no hay entregas registradas'
                          : 'Sin resultados',
                      style: const TextStyle(
                        fontSize: 17,
                        color: AppColors.textoSuave,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverToBoxAdapter(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (var i = 0; i < lista.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            indent: 20,
                            endIndent: 20,
                            color: AppColors.borde,
                          ),
                        EntregaTile(entrega: lista[i]),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
