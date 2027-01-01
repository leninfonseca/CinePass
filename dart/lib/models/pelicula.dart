import '../utils/validaciones.dart';
import 'entidad.dart';

class Pelicula extends Entidad {
  String _titulo;
  String _genero;
  int _duracion;
  bool _activa;

  Pelicula({
    int? id,
    required String titulo,
    required String genero,
    required int duracion,
    this._activa = true,
  }) : _titulo = textoValido(titulo, 'Título', 150),
       _genero = textoValido(genero, 'Género', 60),
       _duracion = enteroValido(duracion, 'Duración', 1, 999),
       super(id);

  String get titulo => _titulo;
  set titulo(String valor) => _titulo = textoValido(valor, 'Título', 150);
  String get genero => _genero;
  set genero(String valor) => _genero = textoValido(valor, 'Género', 60);
  int get duracion => _duracion;
  set duracion(int valor) =>
      _duracion = enteroValido(valor, 'Duración', 1, 999);
  // Encapsulación explícita según el requisito de POO.
  // ignore: unnecessary_getters_setters
  bool get activa => _activa;
  set activa(bool valor) => _activa = valor;

  @override
  void validar() {
    textoValido(titulo, 'Título', 150);
    textoValido(genero, 'Género', 60);
    enteroValido(duracion, 'Duración', 1, 999);
  }

  @override
  Map<String, dynamic> toMap() {
    validar();
    return {
      'titulo': titulo,
      'genero': genero,
      'duracion': duracion,
      'activa': activa,
    };
  }

  factory Pelicula.fromMap(Map<String, dynamic> map) => Pelicula(
    id: leerId(map['id']),
    titulo: map['titulo'] as String,
    genero: map['genero'] as String,
    duracion: leerEntero(map['duracion']),
    activa: map['activa'] as bool,
  );

  @override
  String get descripcion =>
      '${id ?? '-'} | $titulo | $genero | $duracion min | ${activa ? 'Activa' : 'Inactiva'}';
}
