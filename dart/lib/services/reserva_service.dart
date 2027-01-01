import '../models/disponibilidad.dart';
import '../models/reserva.dart';
import '../repositories/reserva_repository.dart';

class ReservaService {
  final ReservaRepository repositorio;
  ReservaService(this.repositorio);

  Future<Disponibilidad> consultarDisponibilidad(int sesionId) =>
      repositorio.consultarDisponibilidad(sesionId);

  int calcularImporte(Disponibilidad disponibilidad, Iterable<int> butacas) =>
      disponibilidad.calcularImporte(butacas);

  Future<Reserva> registrarReserva(Reserva reserva) async {
    final disponibilidad = await consultarDisponibilidad(reserva.sesionId);
    calcularImporte(disponibilidad, reserva.butacas);
    // La consulta previa ayuda al gestor, pero no bloquea la sala.
    // La RPC comprueba de nuevo la exclusividad de forma transaccional.
    return repositorio.insertar(reserva);
  }

  Future<Reserva> modificarReserva(Reserva reserva) async {
    final original = await repositorio.buscarPorId(reserva.idRequerido);
    if (original.sesionId != reserva.sesionId) {
      throw ArgumentError('No puede cambiarse la sesión de una reserva.');
    }
    final disponibilidad = await consultarDisponibilidad(reserva.sesionId);
    final propias = original.butacas.toSet();
    final otras = disponibilidad.ocupadas.difference(propias);
    for (final n in reserva.butacas) {
      if (n > disponibilidad.aforo || otras.contains(n)) {
        throw StateError('La butaca $n no está disponible.');
      }
    }
    return repositorio.actualizar(reserva);
  }
}
