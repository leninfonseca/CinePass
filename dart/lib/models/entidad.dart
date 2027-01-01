import '../utils/validaciones.dart';

/// Contrato común de los modelos persistentes.
abstract class Entidad {
  final int? _id;
  Entidad([int? id]) : _id = id == null ? null : enteroValido(id, 'ID', 1);

  int? get id => _id;
  int get idRequerido =>
      _id ?? (throw StateError('El registro todavía no tiene ID.'));
  void validar();
  Map<String, dynamic> toMap();
  String get descripcion;

  @override
  String toString() => descripcion;
}
