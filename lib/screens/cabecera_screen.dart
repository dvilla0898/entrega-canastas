import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';
import 'home_shell.dart';

/// Selección de la cabecera: año y sociedad. Al continuar descarga el
/// personal si aún no está en el dispositivo.
class CabeceraScreen extends StatefulWidget {
  const CabeceraScreen({super.key, this.puedeCerrar = false});

  /// True si se abrió desde el inicio para cambiar la cabecera.
  final bool puedeCerrar;

  @override
  State<CabeceraScreen> createState() => _CabeceraScreenState();
}

class _CabeceraScreenState extends State<CabeceraScreen> {
  late int _anio;
  Sociedad? _sociedad;
  Map<String, DescargaPersonal?> _descargas = const {};

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _anio = state.anio ?? state.anios.first;
    _sociedad = state.sociedad;
    _cargarDescargas();
  }

  Future<void> _cargarDescargas() async {
    final state = context.read<AppState>();
    final anio = _anio;
    final mapa = <String, DescargaPersonal?>{
      for (final s in state.sociedades)
        s.codigo: await state.descargaDe(anio, s),
    };
    if (mounted && anio == _anio) setState(() => _descargas = mapa);
  }

  Future<void> _continuar() async {
    final sociedad = _sociedad;
    if (sociedad == null) return;
    final state = context.read<AppState>();
    try {
      await state.seleccionarCabecera(_anio, sociedad);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo descargar el personal: $e')),
      );
      return;
    }
    if (!mounted) return;
    if (widget.puedeCerrar) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomeShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final descargando = state.descargando;
    final yaDescargado =
        _sociedad != null && _descargas[_sociedad!.codigo] != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: widget.puedeCerrar
                        ? IconButton.filled(
                            tooltip: 'Cerrar',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.negro,
                            ),
                            onPressed: descargando
                                ? null
                                : () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          )
                        : const SizedBox(height: 48),
                  ),
                  const Center(child: LogoCanasta(size: 130)),
                  const SizedBox(height: 20),
                  const Text(
                    'Elige el año y la sociedad para registrar las entregas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _Etiqueta('Año'),
                  Row(
                    children: [
                      for (final anio in state.anios) ...[
                        Expanded(
                          child: _OpcionAnio(
                            anio: anio,
                            seleccionado: anio == _anio,
                            onTap: descargando
                                ? null
                                : () {
                                    setState(() {
                                      _anio = anio;
                                      _descargas = const {};
                                    });
                                    _cargarDescargas();
                                  },
                          ),
                        ),
                        if (anio != state.anios.last) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _Etiqueta('Sociedad'),
                  for (final s in state.sociedades)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OpcionSociedad(
                        sociedad: s,
                        descarga: _descargas[s.codigo],
                        seleccionada: s == _sociedad,
                        onTap: descargando
                            ? null
                            : () => setState(() => _sociedad = s),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  Text(
                    _sociedad == null
                        ? 'Selecciona una sociedad'
                        : yaDescargado
                        ? 'El personal ya está en el dispositivo'
                        : 'Se descargará el personal de la sociedad',
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textoSuave,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _sociedad == null || descargando
                        ? null
                        : _continuar,
                    child: descargando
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
                              Text('Descargando personal…'),
                            ],
                          )
                        : Text(
                            yaDescargado
                                ? 'Continuar'
                                : 'Descargar y continuar',
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColors.textoSuave,
        ),
      ),
    );
  }
}

BoxDecoration _decoracionOpcion(bool seleccionado) => BoxDecoration(
  color: seleccionado ? AppColors.menta : Colors.white,
  borderRadius: BorderRadius.circular(22),
  border: Border.all(
    color: seleccionado ? AppColors.mentaBorde : AppColors.borde,
    width: seleccionado ? 3 : 1.5,
  ),
);

class _OpcionAnio extends StatelessWidget {
  const _OpcionAnio({
    required this.anio,
    required this.seleccionado,
    required this.onTap,
  });

  final int anio;
  final bool seleccionado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: seleccionado,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 64,
          alignment: Alignment.center,
          decoration: _decoracionOpcion(seleccionado),
          child: Text(
            '$anio',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: seleccionado ? AppColors.texto : AppColors.textoSuave,
            ),
          ),
        ),
      ),
    );
  }
}

class _OpcionSociedad extends StatelessWidget {
  const _OpcionSociedad({
    required this.sociedad,
    required this.descarga,
    required this.seleccionada,
    required this.onTap,
  });

  final Sociedad sociedad;
  final DescargaPersonal? descarga;
  final bool seleccionada;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final d = descarga;
    return Semantics(
      button: true,
      selected: seleccionada,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: _decoracionOpcion(seleccionada),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sociedad.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d == null
                          ? 'Sociedad ${sociedad.codigo}'
                          : 'Sociedad ${sociedad.codigo} · ${d.total} personas',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textoSuave,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (d != null)
                const Insignia(
                  texto: 'Descargado',
                  icono: Icons.download_done_rounded,
                  color: Colors.white,
                  fondo: AppColors.mentaBorde,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
