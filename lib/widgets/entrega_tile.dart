import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'comunes.dart';

/// Fila del listado de entregas: nombre, documento, fecha y hora, método y
/// estado de sincronización.
class EntregaTile extends StatelessWidget {
  const EntregaTile({super.key, required this.entrega});

  final Entrega entrega;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconoCirculo(
            icono: entrega.metodo == MetodoRegistro.qr
                ? Icons.qr_code_2_rounded
                : Icons.keyboard_alt_outlined,
            size: 48,
            fondo: AppColors.menta,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entrega.nombre,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Doc. ${entrega.documento} · ${entrega.metodo.etiqueta}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textoSuave,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: AppColors.textoSuave,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            formatoFechaHora.format(entrega.fechaHora),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (entrega.sincronizado)
                      const Insignia(
                        texto: 'Sincronizado',
                        icono: Icons.cloud_done_rounded,
                        color: AppColors.verdeOscuro,
                        fondo: AppColors.menta,
                      )
                    else
                      const Insignia(
                        texto: 'Pendiente',
                        icono: Icons.cloud_upload_outlined,
                        color: AppColors.ambar,
                        fondo: AppColors.ambarFondo,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
