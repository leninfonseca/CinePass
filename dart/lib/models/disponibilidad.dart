import '../utils/validaciones.dart';

class Disponibilidad {
  final int sesionId;
  final int aforo;
  final int precioCentimos;
  final Set<int> _ocupadas;

  Disponibilidad({
    required this.sesionId,
    required this.aforo,
    required this.precioCentimos,
    required Iterable<int> ocupadas,
  }) : _ocupadas = Set<int>.of(ocupadas) {
    enteroValido(sesionId, 'Sesión', 1);
    enteroValido(aforo, 'Aforo', 1, 500);
    enteroValido(precioCentimos, 'Precio en céntimos', 0);
    for (final n in _ocupadas) {
      enteroValido(n, 'Butaca ocupada', 1, aforo);
    }
  }

  Set<int> get ocupadas => Set<int>.unmodifiable(_ocupadas);
  List<int> get libres => List<int>.generate(
    aforo,
    (i) => i + 1,
  ).where((n) => !_ocupadas.contains(n)).toList();

  /// Estimación para una reserva nueva; la RPC calcula el importe definitivo.
  int calcularImporte(Iterable<int> seleccion) {
    final lista = butacasValidas(seleccion);
    for (final n in lista) {
      enteroValido(n, 'Butaca', 1, aforo);
      if (_ocupadas.contains(n)) {
        throw StateError('La butaca $n está ocupada.');
      }
    }
    return lista.fold<int>(0, (total, _) => total + precioCentimos);
  }

  factory Disponibilidad.fromMap(Map<String, dynamic> map) => Disponibilidad(
    sesionId: leerId(map['sesion_id']),
    aforo: leerEntero(map['aforo']),
    precioCentimos: centimosValidos(leerNumero(map['precio'])),
    ocupadas: (map['ocupadas'] as List<dynamic>).map(leerEntero),
  );
}
