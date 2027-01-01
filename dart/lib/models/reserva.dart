import '../utils/validaciones.dart';
import 'entidad.dart';

class Reserva extends Entidad {
  final int _sesionId;
  String _cliente;
  List<int> _butacas;
  final String? _referencia;
  final DateTime? _fechaReserva;
  final int? _totalCentimos;

  Reserva({
    int? id,
    required int sesionId,
    required String cliente,
    required Iterable<int> butacas,
    this._referencia,
    this._fechaReserva,
    int? totalCentimos,
  }) : _sesionId = enteroValido(sesionId, 'Sesión', 1),
       _cliente = textoValido(cliente, 'Cliente', 120),
       _butacas = butacasValidas(butacas),
       _totalCentimos = totalCentimos == null
           ? null
           : enteroValido(totalCentimos, 'Importe total', 0),
       super(id);

  int get sesionId => _sesionId;
  String get cliente => _cliente;
  set cliente(String valor) => _cliente = textoValido(valor, 'Cliente', 120);
  List<int> get butacas => List<int>.unmodifiable(_butacas);
  set butacas(Iterable<int> valores) => _butacas = butacasValidas(valores);
  String? get referencia => _referencia;
  DateTime? get fechaReserva => _fechaReserva;
  int? get totalCentimos => _totalCentimos;

  @override
  void validar() {
    textoValido(cliente, 'Cliente', 120);
    butacasValidas(butacas);
  }

  /// Mapa de negocio, no una fila plana: la escritura es una RPC atómica.
  @override
  Map<String, dynamic> toMap() {
    validar();
    return {'sesion_id': sesionId, 'cliente': cliente, 'butacas': butacas};
  }

  factory Reserva.fromMap(Map<String, dynamic> map) {
    final nested = map['butacas_reservadas'];
    late List<int> numeros;
    late int total;
    if (nested is List<dynamic>) {
      final filas = nested
          .map(
            (Object? item) =>
                Map<String, dynamic>.from(item as Map<String, dynamic>),
          )
          .toList();
      numeros = filas.map((fila) => leerEntero(fila['numero'])).toList();
      total = filas.fold<int>(
        0,
        (suma, fila) =>
            suma + centimosValidos(leerNumero(fila['importe_aplicado'])),
      );
    } else {
      numeros = (map['butacas'] as List<dynamic>).map(leerEntero).toList();
      // El total acumulado puede ser mayor que el máximo de una butaca.
      total = (leerNumero(map['total']) * 100).round();
    }
    return Reserva(
      id: leerId(map['id']),
      sesionId: leerId(map['sesion_id']),
      cliente: map['cliente'] as String,
      butacas: numeros,
      referencia: map['referencia'] as String,
      fechaReserva: DateTime.parse(map['fecha_reserva'] as String),
      totalCentimos: total,
    );
  }

  @override
  String get descripcion =>
      '${referencia ?? id ?? '-'} | Sesión $sesionId | $cliente | Butacas ${butacas.join(', ')} | ${totalCentimos == null ? 'Por confirmar' : euros(totalCentimos!)}';
}
