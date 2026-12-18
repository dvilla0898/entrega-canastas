import '../models/models.dart';

/// Datos de prueba que reemplazan, por ahora, la descarga real de personal.
///
/// Los nombres y documentos son ficticios. El padrón se genera de forma
/// determinista para que un mismo año y una misma sociedad devuelvan siempre
/// las mismas personas.
class MockData {
  MockData._();

  static const sociedades = <Sociedad>[
    Sociedad(codigo: '1000', nombre: 'Agroindustrial Los Andes S.A.C.'),
    Sociedad(codigo: '2000', nombre: 'Comercializadora del Pacífico S.A.'),
    Sociedad(codigo: '3000', nombre: 'Servicios Logísticos del Sur S.R.L.'),
  ];

  /// Personas fijas, fáciles de recordar para probar la app.
  static const _fijas = <String, List<Persona>>{
    '1000': [
      Persona(
        documento: '12345678',
        nombre: 'María Fernanda Quispe Rojas',
        area: 'Recursos Humanos',
      ),
      Persona(
        documento: '87654321',
        nombre: 'José Luis Huamán Torres',
        area: 'Producción',
      ),
    ],
    '2000': [
      Persona(
        documento: '11223344',
        nombre: 'Ana Lucía Mendoza Vargas',
        area: 'Ventas',
      ),
    ],
    '3000': [
      Persona(
        documento: '44332211',
        nombre: 'Carlos Alberto Ramírez Flores',
        area: 'Almacén',
      ),
    ],
  };

  static const _nombres = [
    'Rosa',
    'Juan',
    'Lucía',
    'Pedro',
    'Carmen',
    'Miguel',
    'Elena',
    'Jorge',
    'Patricia',
    'Luis',
    'Sofía',
    'Ricardo',
    'Gabriela',
    'Fernando',
    'Daniela',
    'Raúl',
    'Valeria',
    'Andrés',
    'Isabel',
    'Víctor',
  ];

  static const _apellidos = [
    'García',
    'Rodríguez',
    'López',
    'Sánchez',
    'Torres',
    'Flores',
    'Rivera',
    'Gómez',
    'Díaz',
    'Cruz',
    'Morales',
    'Ortiz',
    'Castillo',
    'Romero',
    'Chávez',
    'Vega',
    'Paredes',
    'Salazar',
    'Espinoza',
    'Medina',
  ];

  static const _areas = [
    'Producción',
    'Almacén',
    'Ventas',
    'Administración',
    'Mantenimiento',
    'Logística',
    'Calidad',
    'Recursos Humanos',
  ];

  static const _personasGeneradas = 40;

  /// Padrón de personal para un año y una sociedad.
  ///
  /// Cada año cambia un poco: algunas personas no figuran y entran otras
  /// nuevas, como ocurriría con ceses e ingresos.
  static List<Persona> personal(int anio, String codigoSociedad) {
    final indice = sociedades.indexWhere((s) => s.codigo == codigoSociedad);
    if (indice < 0) return const [];

    final lista = <Persona>[...?_fijas[codigoSociedad]];
    for (var i = 0; i < _personasGeneradas; i++) {
      // Rotación anual: la persona i no figura en los años en que coincide.
      if ((i + anio) % 10 == 0) continue;
      lista.add(_generar(indice, i));
    }
    // Ingresos del año.
    for (var i = 0; i < 3; i++) {
      lista.add(_generar(indice, 100 + (anio % 100) * 3 + i));
    }
    return lista;
  }

  static Persona _generar(int sociedad, int i) {
    final semilla = sociedad * 7 + i;
    final numero = 40000000 + sociedad * 1000000 + (i * 7919) % 1000000;
    final nombre = _nombres[semilla % _nombres.length];
    final ap1 = _apellidos[(semilla * 3) % _apellidos.length];
    final ap2 = _apellidos[(semilla * 7 + 5) % _apellidos.length];
    return Persona(
      documento: numero.toString(),
      nombre: '$nombre $ap1 $ap2',
      area: _areas[(semilla * 5) % _areas.length],
    );
  }
}
