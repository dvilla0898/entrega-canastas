/// Modelos de dominio de la app de entrega de canastas.
library;

/// Empresa (sociedad) a la que pertenece el personal.
class Sociedad {
  const Sociedad({required this.codigo, required this.nombre});

  final String codigo;
  final String nombre;

  String get etiqueta => '$codigo · $nombre';

  @override
  bool operator ==(Object other) => other is Sociedad && other.codigo == codigo;

  @override
  int get hashCode => codigo.hashCode;
}

/// Persona del padrón de personal descargado para un año y una sociedad.
class Persona {
  const Persona({
    required this.documento,
    required this.nombre,
    required this.area,
  });

  final String documento;
  final String nombre;
  final String area;
}

/// Cómo se capturó el documento al registrar la entrega.
enum MetodoRegistro {
  qr('QR'),
  manual('Digitado');

  const MetodoRegistro(this.etiqueta);

  final String etiqueta;

  static MetodoRegistro desdeNombre(String nombre) => MetodoRegistro.values
      .firstWhere((m) => m.name == nombre, orElse: () => MetodoRegistro.manual);
}

/// Registro de que una persona recibió su canasta.
class Entrega {
  const Entrega({
    this.id,
    required this.anio,
    required this.sociedad,
    required this.documento,
    required this.nombre,
    required this.area,
    required this.fechaHora,
    required this.metodo,
    this.sincronizado = false,
    this.fechaSync,
  });

  final int? id;
  final int anio;
  final String sociedad;
  final String documento;
  final String nombre;
  final String area;

  /// Momento en que se escaneó o digitó el documento.
  final DateTime fechaHora;
  final MetodoRegistro metodo;
  final bool sincronizado;
  final DateTime? fechaSync;

  Entrega copyWith({int? id, bool? sincronizado, DateTime? fechaSync}) =>
      Entrega(
        id: id ?? this.id,
        anio: anio,
        sociedad: sociedad,
        documento: documento,
        nombre: nombre,
        area: area,
        fechaHora: fechaHora,
        metodo: metodo,
        sincronizado: sincronizado ?? this.sincronizado,
        fechaSync: fechaSync ?? this.fechaSync,
      );

  Map<String, Object?> toMap() => {
    'id': id,
    'anio': anio,
    'sociedad': sociedad,
    'documento': documento,
    'nombre': nombre,
    'area': area,
    'fecha_hora': fechaHora.toIso8601String(),
    'metodo': metodo.name,
    'sincronizado': sincronizado ? 1 : 0,
    'fecha_sync': fechaSync?.toIso8601String(),
  };

  factory Entrega.fromMap(Map<String, Object?> m) => Entrega(
    id: m['id'] as int?,
    anio: m['anio'] as int,
    sociedad: m['sociedad'] as String,
    documento: m['documento'] as String,
    nombre: m['nombre'] as String,
    area: (m['area'] as String?) ?? '',
    fechaHora: DateTime.parse(m['fecha_hora'] as String),
    metodo: MetodoRegistro.desdeNombre(m['metodo'] as String),
    sincronizado: (m['sincronizado'] as int) == 1,
    fechaSync: m['fecha_sync'] == null
        ? null
        : DateTime.parse(m['fecha_sync'] as String),
  );
}

/// Resumen de la última descarga de personal para un año y una sociedad.
class DescargaPersonal {
  const DescargaPersonal({
    required this.anio,
    required this.sociedad,
    required this.fecha,
    required this.total,
  });

  final int anio;
  final String sociedad;
  final DateTime fecha;
  final int total;
}

/// Lanzada cuando se intenta registrar dos veces a la misma persona.
class EntregaDuplicadaException implements Exception {
  const EntregaDuplicadaException(this.existente);

  final Entrega existente;

  @override
  String toString() =>
      'La persona ${existente.documento} ya tiene una entrega registrada.';
}

/// Normaliza el documento leído por QR o digitado: sin espacios y en
/// mayúsculas.
String normalizarDocumento(String valor) =>
    valor.replaceAll(RegExp(r'\s+'), '').toUpperCase();
