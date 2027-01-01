/// Validaciones reutilizadas por los modelos, la consola y los repositorios.
String textoValido(String valor, String campo, int maximo) {
  final limpio = valor.trim();
  if (limpio.isEmpty || limpio.length > maximo) {
    throw ArgumentError('$campo debe tener entre 1 y $maximo caracteres.');
  }
  return limpio;
}

int enteroValido(int valor, String campo, int minimo, [int? maximo]) {
  if (valor < minimo || (maximo != null && valor > maximo)) {
    throw ArgumentError('$campo fuera del rango permitido.');
  }
  return valor;
}

/// Redondea únicamente el error de representación binaria; no acepta
/// importes con más de dos posiciones decimales.
int centimosValidos(num valor) {
  if (!valor.isFinite || valor < 0 || valor > 99999999.99) {
    throw ArgumentError(
      'El importe debe ser positivo o cero y estar dentro del rango.',
    );
  }
  final escalado = valor * 100;
  final redondo = escalado.round();
  if ((escalado - redondo).abs() > 0.00001) {
    throw ArgumentError('El importe admite un máximo de dos decimales.');
  }
  return redondo;
}

List<int> butacasValidas(Iterable<int> valores) {
  final lista = valores.toList();
  if (lista.isEmpty || lista.length > 500) {
    throw ArgumentError('Selecciona al menos una butaca.');
  }
  for (final n in lista) {
    enteroValido(n, 'Butaca', 1, 500);
  }
  if (lista.toSet().length != lista.length) {
    throw ArgumentError('No se permiten butacas repetidas.');
  }
  lista.sort();
  return lista;
}

int leerId(Object? valor) => enteroValido((valor as num).toInt(), 'ID', 1);
int leerEntero(Object? valor) => (valor as num).toInt();
num leerNumero(Object? valor) =>
    valor is String ? num.parse(valor) : valor as num;
String euros(int centimos) =>
    '${(centimos / 100).toStringAsFixed(2).replaceAll('.', ',')} €';

String patronLike(String texto) {
  // Se buscan caracteres literales, no comodines aportados por el usuario.
  return '%${texto.trim().replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
}
