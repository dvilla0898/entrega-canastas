import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';
import '../widgets/entrega_tile.dart';
import 'cabecera_screen.dart';
import 'registro_flow.dart';

/// Pantalla principal: cabecera, resumen del avance y acciones de registro.
class InicioTab extends StatelessWidget {
  const InicioTab({
    super.key,
    required this.onVerEntregas,
    required this.onSincronizar,
  });

  final VoidCallback onVerEntregas;
  final VoidCallback onSincronizar;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final ultimas = state.entregas.take(3).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _ChipSuperior(
                key: const Key('chip-pendientes-sync'),
                icono: Icons.cloud_upload_rounded,
                color: AppColors.verde,
                texto: '${state.pendientesSyncTotal}',
                tooltip: 'Entregas por sincronizar',
                onTap: onSincronizar,
              ),
              const SizedBox(width: 8),
              _ChipSuperior(
                icono: Icons.redeem_rounded,
                color: const Color(0xFFE5533D),
                texto: '${state.entregadasHoy}',
                tooltip: 'Entregas de hoy',
                onTap: onVerEntregas,
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Cambiar año y sociedad',
                iconSize: 28,
                icon: const Icon(Icons.calendar_month_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) => const CabeceraScreen(puedeCerrar: true),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Entregas', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 6),
          Text(
            '${state.anio} · ${state.sociedad?.nombre ?? ''}',
            style: const TextStyle(fontSize: 19),
          ),
          const SizedBox(height: 28),
          SectionHeader(
            titulo: 'Resumen',
            accion: 'Detalle',
            onAccion: onVerEntregas,
          ),
          _ResumenCard(state: state),
          const SizedBox(height: 32),
          const SectionHeader(titulo: 'Registrar'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _AccionRegistro(
                  key: const Key('accion-qr'),
                  icono: Icons.qr_code_scanner_rounded,
                  titulo: 'Escanear QR',
                  subtitulo: 'Con la cámara',
                  destacado: true,
                  onTap: () => registrarConQr(context),
                ),
                const Divider(
                  height: 1.5,
                  thickness: 1.5,
                  color: AppColors.borde,
                ),
                _AccionRegistro(
                  key: const Key('accion-manual'),
                  icono: Icons.dialpad_rounded,
                  titulo: 'Digitar documento',
                  subtitulo: 'Con el teclado',
                  onTap: () => registrarManual(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SectionHeader(
            titulo: 'Últimos registros',
            accion: ultimas.isEmpty ? null : 'Ver todos',
            onAccion: onVerEntregas,
          ),
          if (ultimas.isEmpty)
            const AppCard(
              child: Text(
                'Aún no hay entregas registradas para esta sociedad.',
                style: TextStyle(fontSize: 15, color: AppColors.textoSuave),
              ),
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [for (final e in ultimas) EntregaTile(entrega: e)],
              ),
            ),
        ],
      ),
    );
  }
}

class _ResumenCard extends StatelessWidget {
  const _ResumenCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final total = state.totalPersonal;
    final avance = total == 0 ? 0.0 : state.totalEntregadas / total;
    final descarga = state.descarga;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Cifra(
                        key: const Key('cifra-entregadas'),
                        valor: state.totalEntregadas,
                        etiqueta: 'Entregadas',
                      ),
                    ),
                    ArcGauge(
                      valor: avance,
                      size: 150,
                      child: Cifra(
                        key: const Key('cifra-pendientes'),
                        valor: state.totalPendientesEntrega,
                        etiqueta: 'Pendientes',
                        grande: true,
                      ),
                    ),
                    Expanded(
                      child: Cifra(valor: total, etiqueta: 'Personal'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: BarraMetrica(
                        etiqueta: 'Avance',
                        valor: state.totalEntregadas,
                        total: total,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: BarraMetrica(
                        etiqueta: 'Sincronizado',
                        valor: state.sincronizadasCabecera,
                        total: state.totalEntregadas,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: BarraMetrica(
                        etiqueta: 'Hoy',
                        valor: state.entregadasHoy,
                        total: state.totalEntregadas,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: AppColors.menta,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.download_done_rounded,
                  size: 20,
                  color: AppColors.verdeOscuro,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    descarga == null
                        ? 'Personal sin descargar'
                        : 'Personal descargado: '
                              '${formatoFechaHoraCorta.format(descarga.fecha)}',
                    style: const TextStyle(fontSize: 15),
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

class _AccionRegistro extends StatelessWidget {
  const _AccionRegistro({
    super.key,
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
    this.destacado = false,
  });

  final IconData icono;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            IconoCirculo(
              icono: icono,
              size: 52,
              fondo: destacado ? AppColors.menta : AppColors.pista,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          titulo,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textoSuave,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: destacado ? AppColors.negro : AppColors.pista,
              ),
              child: Icon(Icons.add_rounded, size: 30, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipSuperior extends StatelessWidget {
  const _ChipSuperior({
    super.key,
    required this.icono,
    required this.color,
    required this.texto,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icono;
  final Color color;
  final String texto;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Icon(icono, color: color, size: 28),
              const SizedBox(width: 6),
              Text(
                texto,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
