import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';

/// Envío de las entregas a la web (simulado) y actualización del personal.
class SyncTab extends StatefulWidget {
  const SyncTab({super.key});

  @override
  State<SyncTab> createState() => _SyncTabState();
}

class _SyncTabState extends State<SyncTab> {
  ResultadoSync? _ultimo;

  Future<void> _sincronizar() async {
    final resultado = await context.read<AppState>().sincronizar();
    if (!mounted) return;
    setState(() => _ultimo = resultado);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !resultado.ok
              ? resultado.error!
              : resultado.enviadas == 0
              ? 'No hay entregas pendientes'
              : '${resultado.enviadas} entregas sincronizadas',
        ),
      ),
    );
  }

  Future<void> _actualizarPersonal() async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.actualizarPersonal();
      messenger.showSnackBar(
        SnackBar(content: Text('Personal actualizado: ${state.totalPersonal}')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo descargar el personal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pendientes = state.pendientesSyncTotal;
    final ultimaSync = state.ultimaSync;
    final ultimo = _ultimo;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text('Sincronizar', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 6),
          const Text(
            'Envía a la web las entregas registradas en este teléfono.',
            style: TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 28),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  child: Column(
                    children: [
                      IconoCirculo(
                        icono: pendientes == 0
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_upload_rounded,
                        fondo: AppColors.menta,
                        size: 80,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '$pendientes',
                        key: const Key('total-pendientes-sync'),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),
                      Text(
                        pendientes == 1
                            ? 'entrega por sincronizar'
                            : 'entregas por sincronizar',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textoSuave,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: state.sincronizando || pendientes == 0
                            ? null
                            : _sincronizar,
                        child: state.sincronizando
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: AppColors.texto,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Sincronizando…'),
                                ],
                              )
                            : const Text('Sincronizar ahora'),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: ultimo != null && !ultimo.ok
                      ? AppColors.rojoFondo
                      : AppColors.menta,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Text(
                    ultimo != null && !ultimo.ok
                        ? ultimo.error!
                        : ultimaSync == null
                        ? 'Aún no se ha sincronizado'
                        : 'Última sincronización: '
                              '${formatoFechaHora.format(ultimaSync)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const SectionHeader(titulo: 'Esta sociedad'),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Cifra(
                    valor: state.totalEntregadas,
                    etiqueta: 'Entregadas',
                  ),
                ),
                Expanded(
                  child: Cifra(
                    valor: state.sincronizadasCabecera,
                    etiqueta: 'Sincronizadas',
                  ),
                ),
                Expanded(
                  child: Cifra(
                    valor: state.pendientesSyncCabecera,
                    etiqueta: 'Pendientes',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const SectionHeader(titulo: 'Personal'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  state.descarga == null
                      ? 'Personal sin descargar'
                      : '${state.totalPersonal} personas descargadas el '
                            '${formatoFechaHoraCorta.format(state.descarga!.fecha)}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Las entregas ya registradas se conservan al actualizar.',
                  style: TextStyle(fontSize: 14, color: AppColors.textoSuave),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: state.descargando ? null : _actualizarPersonal,
                  icon: state.descargando
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded),
                  label: Text(
                    state.descargando ? 'Descargando…' : 'Actualizar personal',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
