import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';
import 'scanner_screen.dart';

/// Abre la cámara, lee el QR y continúa con el registro.
Future<void> registrarConQr(BuildContext context) async {
  final valor = await Navigator.of(context)
      .push<String>(MaterialPageRoute(builder: (_) => const ScannerScreen()));
  if (valor == null || !context.mounted) return;
  await procesarDocumento(context, valor, MetodoRegistro.qr);
}

/// Pide el documento por teclado y continúa con el registro.
Future<void> registrarManual(BuildContext context) async {
  final valor = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const DocumentoSheet(),
  );
  if (valor == null || !context.mounted) return;
  await procesarDocumento(context, valor, MetodoRegistro.manual);
}

/// Busca el documento, muestra el resultado y, si la persona puede recibir
/// su canasta y se confirma, registra la entrega.
Future<void> procesarDocumento(
  BuildContext context,
  String documento,
  MetodoRegistro metodo,
) async {
  final state = context.read<AppState>();
  var resultado = await state.buscar(documento, metodo);
  if (!context.mounted) return;

  final confirmado = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ResultadoSheet(resultado: resultado),
  );
  if (confirmado != true || resultado is! PersonaEncontrada) return;
  if (!context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  try {
    final entrega = await state.registrar(resultado);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Entrega registrada: ${entrega.nombre} · '
            '${formatoHora.format(entrega.fechaHora)}',
          ),
          action: metodo == MetodoRegistro.qr
              ? SnackBarAction(
                  label: 'Escanear otro',
                  textColor: AppColors.verde,
                  onPressed: () {
                    if (context.mounted) registrarConQr(context);
                  },
                )
              : null,
        ),
      );
  } on EntregaDuplicadaException catch (e) {
    // Otra captura registró a la misma persona mientras se confirmaba.
    if (!context.mounted) return;
    resultado = EntregaYaRegistrada(e.existente);
    await showModalBottomSheet<bool>(
      context: context,
      builder: (_) => ResultadoSheet(resultado: resultado),
    );
  }
}

/// Hoja para digitar el número de documento.
class DocumentoSheet extends StatefulWidget {
  const DocumentoSheet({super.key});

  @override
  State<DocumentoSheet> createState() => _DocumentoSheetState();
}

class _DocumentoSheetState extends State<DocumentoSheet> {
  final _form = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _buscar() {
    if (_form.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Digitar documento',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'Ingresa el número de documento de la persona.',
              style: TextStyle(color: AppColors.textoSuave, fontSize: 15),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('campo-documento'),
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.search,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
              decoration: const InputDecoration(
                hintText: 'N.º de documento',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) {
                final valor = v?.trim() ?? '';
                if (valor.isEmpty) return 'Ingresa el número de documento';
                if (valor.length < 8) return 'Debe tener al menos 8 dígitos';
                return null;
              },
              onFieldSubmitted: (_) => _buscar(),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _buscar, child: const Text('Buscar')),
          ],
        ),
      ),
    );
  }
}

/// Muestra el resultado de la búsqueda. Devuelve true si se confirmó la
/// entrega.
class ResultadoSheet extends StatelessWidget {
  const ResultadoSheet({super.key, required this.resultado});

  final ResultadoBusqueda resultado;

  @override
  Widget build(BuildContext context) {
    final r = resultado;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: switch (r) {
          PersonaEncontrada() => _Encontrada(r),
          EntregaYaRegistrada() => _YaRegistrada(r),
          PersonaNoEncontrada() => _NoEncontrada(r),
        },
      ),
    );
  }
}

class _Encontrada extends StatelessWidget {
  const _Encontrada(this.r);

  final PersonaEncontrada r;

  @override
  Widget build(BuildContext context) {
    final iniciales = r.persona.nombre
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0])
        .join();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.menta,
              shape: BoxShape.circle,
            ),
            child: Text(
              iniciales,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: AppColors.verdeOscuro,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          r.persona.nombre,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Doc. ${r.persona.documento} · ${r.persona.area}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.textoSuave),
        ),
        const SizedBox(height: 20),
        AppCard(
          color: AppColors.menta,
          borderColor: AppColors.mentaBorde,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Icon(
                r.metodo == MetodoRegistro.qr
                    ? Icons.qr_code_2_rounded
                    : Icons.keyboard_alt_outlined,
                color: AppColors.verdeOscuro,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${r.metodo.etiqueta} el '
                  '${formatoFechaHora.format(r.capturadoEn)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Confirmar entrega'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: AppColors.textoSuave),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}

class _YaRegistrada extends StatelessWidget {
  const _YaRegistrada(this.r);

  final EntregaYaRegistrada r;

  @override
  Widget build(BuildContext context) {
    final e = r.entrega;
    return _Aviso(
      icono: Icons.inventory_2_outlined,
      color: AppColors.ambar,
      fondo: AppColors.ambarFondo,
      titulo: 'Ya recibió su canasta',
      detalle:
          '${e.nombre}\nDoc. ${e.documento}\n'
          'Registrado el ${formatoFechaHora.format(e.fechaHora)} '
          '(${e.metodo.etiqueta.toLowerCase()})',
    );
  }
}

class _NoEncontrada extends StatelessWidget {
  const _NoEncontrada(this.r);

  final PersonaNoEncontrada r;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return _Aviso(
      icono: Icons.person_search_outlined,
      color: AppColors.rojo,
      fondo: AppColors.rojoFondo,
      titulo: 'Persona no encontrada',
      detalle:
          'El documento ${r.documento} no figura en el personal de '
          '${state.anio} · ${state.sociedad?.nombre ?? ''}',
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icono,
    required this.color,
    required this.fondo,
    required this.titulo,
    required this.detalle,
  });

  final IconData icono;
  final Color color;
  final Color fondo;
  final String titulo;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: IconoCirculo(
            icono: icono,
            color: color,
            fondo: fondo,
            size: 84,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          detalle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            height: 1.4,
            color: AppColors.textoSuave,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Entendido'),
        ),
      ],
    );
  }
}
