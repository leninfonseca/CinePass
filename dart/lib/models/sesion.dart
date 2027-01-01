import '../utils/validaciones.dart';
import 'entidad.dart';

class Sesion extends Entidad {
  int _peliculaId;
  DateTime _fechaHora;
  String _sala;
  int _aforo;
  int _precioCentimos;

  Sesion({
    int? id,
    required int peliculaId,
    required DateTime fechaHora,
    required String sala,
    required int aforo,
    required num precio,
  }) : _peliculaId = enteroValido(peliculaId, 'Película', 1),
       _fechaHora = fechaHora.toUtc(),
       _sala = textoValido(sala, 'Sala', 60),
       _aforo = enteroValido(aforo, 'Aforo', 1, 500),
       _precioCentimos = centimosValidos(precio),
       super(id);

  int get peliculaId => _peliculaId;
  set peliculaId(int valor) => _peliculaId = enteroValido(valor, 'Película', 1);
  DateTime get fechaHora => _fechaHora;
  set fechaHora(DateTime valor) => _fechaHora = valor.toUtc();
  String get sala => _sala;
  set sala(String valor) => _sala = textoValido(valor, 'Sala', 60);
  int get aforo => _aforo;
  set aforo(int valor) => _aforo = enteroValido(valor, 'Aforo', 1, 500);
  int get precioCentimos => _precioCentimos;
  double get precio => _precioCentimos / 100;
  set precio(num valor) => _precioCentimos = centimosValidos(valor);

  @override
  void validar() {
    enteroValido(peliculaId, 'Película', 1);
    textoValido(sala, 'Sala', 60);
    enteroValido(aforo, 'Aforo', 1, 500);
    centimosValidos(precio);
  }

  @override
  Map<String, dynamic> toMap() {
    validar();
    return {
      'pelicula_id': peliculaId,
      'fecha_hora': fechaHora.toIso8601String(),
      'sala': sala,
      'aforo': aforo,
      'precio': precio,
    };
  }

  factory Sesion.fromMap(Map<String, dynamic> map) => Sesion(
    id: leerId(map['id']),
    peliculaId: leerId(map['pelicula_id']),
    fechaHora: DateTime.parse(map['fecha_hora'] as String),
    sala: map['sala'] as String,
    aforo: leerEntero(map['aforo']),
    precio: leerNumero(map['precio']),
  );

  @override
  String get descripcion =>
      '${id ?? '-'} | Película $peliculaId | ${fechaHora.toLocal()} | $sala | $aforo plazas | ${euros(precioCentimos)}';
}
