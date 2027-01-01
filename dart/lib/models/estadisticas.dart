import '../utils/validaciones.dart';

int _importe(Object? valor) => (leerNumero(valor) * 100).round();

class EstadisticaSesion {
  final int sesionId;
  final String titulo;
  final String sala;
  final DateTime fechaHora;
  final int aforo;
  final int ocupadas;
  final int reservas;
  final int ingresosCentimos;

  EstadisticaSesion.fromMap(Map<String, dynamic> map)
    : sesionId = leerId(map['sesion_id']),
      titulo = map['titulo'] as String,
      sala = map['sala'] as String,
      fechaHora = DateTime.parse(map['fecha_hora'] as String),
      aforo = leerEntero(map['aforo']),
      ocupadas = leerEntero(map['ocupadas']),
      reservas = leerEntero(map['reservas']),
      ingresosCentimos = _importe(map['ingresos']);

  double get ocupacion => aforo == 0 ? 0 : ocupadas * 100 / aforo;
}

class Estadisticas {
  final int sesiones;
  final int reservas;
  final int aforo;
  final int ocupadas;
  final int ingresosCentimos;
  final List<EstadisticaSesion> desglose;

  Estadisticas.fromMap(Map<String, dynamic> map)
    : sesiones = leerEntero(map['sesiones']),
      reservas = leerEntero(map['reservas']),
      aforo = leerEntero(map['aforo']),
      ocupadas = leerEntero(map['ocupadas']),
      ingresosCentimos = _importe(map['ingresos']),
      desglose = List<EstadisticaSesion>.unmodifiable(
        (map['desglose'] as List<dynamic>).map(
          (Object? fila) =>
              EstadisticaSesion.fromMap(fila as Map<String, dynamic>),
        ),
      );

  double get ocupacion => aforo == 0 ? 0 : ocupadas * 100 / aforo;
  int get ingresosComprobados =>
      desglose.fold<int>(0, (suma, fila) => suma + fila.ingresosCentimos);
}
