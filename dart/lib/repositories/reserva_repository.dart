import 'package:supabase/supabase.dart';

import '../models/reserva.dart';
import '../models/disponibilidad.dart';
import '../utils/validaciones.dart';
import 'repositorio.dart';

class ReservaRepository implements Repositorio<Reserva> {
  final SupabaseClient _cliente;
  static const _columnas =
      'id,sesion_id,referencia,cliente,fecha_reserva,butacas_reservadas(numero,importe_aplicado)';
  ReservaRepository(this._cliente);

  Map<String, dynamic> _mapa(Object? resultado) {
    if (resultado is! Map<String, dynamic>) {
      throw StateError('Respuesta inesperada de Supabase.');
    }
    return resultado;
  }

  @override
  Future<Reserva> insertar(Reserva entidad) async {
    entidad.validar();
    final mapa = entidad.toMap();
    final Object? respuesta = await _cliente.rpc(
      'reservar_butacas',
      params: {
        'p_sesion_id': mapa['sesion_id'],
        'p_cliente': mapa['cliente'],
        'p_butacas': mapa['butacas'],
      },
    );
    return Reserva.fromMap(_mapa(respuesta));
  }

  @override
  Future<Reserva> buscarPorId(int id) async {
    enteroValido(id, 'Reserva', 1);
    final fila = await _cliente
        .from('reservas')
        .select(_columnas)
        .eq('id', id)
        .maybeSingle();
    if (fila == null) throw StateError('Reserva inexistente.');
    return Reserva.fromMap(fila);
  }

  @override
  Future<List<Reserva>> listar({
    int? sesionId,
    String? cliente,
    bool ascendente = false,
  }) async {
    if (sesionId != null) enteroValido(sesionId, 'Sesión', 1);
    final filas = await leerPaginas((desde, hasta) async {
      var consulta = _cliente.from('reservas').select(_columnas);
      if (sesionId != null) consulta = consulta.eq('sesion_id', sesionId);
      if (cliente != null && cliente.trim().isNotEmpty) {
        consulta = consulta.ilike('cliente', patronLike(cliente));
      }
      return await consulta
          .order('fecha_reserva', ascending: ascendente)
          .order('id', ascending: true)
          .range(desde, hasta);
    });
    return filas.map(Reserva.fromMap).toList();
  }

  @override
  Future<Reserva> actualizar(Reserva entidad) async {
    entidad.validar();
    final Object? respuesta = await _cliente.rpc(
      'modificar_reserva',
      params: {
        'p_reserva_id': entidad.idRequerido,
        'p_cliente': entidad.cliente,
        'p_butacas': entidad.butacas,
      },
    );
    return Reserva.fromMap(_mapa(respuesta));
  }

  @override
  Future<void> eliminar(int id) async {
    enteroValido(id, 'Reserva', 1);
    await _cliente.rpc<int>('cancelar_reserva', params: {'p_reserva_id': id});
  }

  Future<Disponibilidad> consultarDisponibilidad(int sesionId) async {
    enteroValido(sesionId, 'Sesión', 1);
    final Object? respuesta = await _cliente.rpc(
      'disponibilidad',
      params: {'p_sesion_id': sesionId},
    );
    return Disponibilidad.fromMap(_mapa(respuesta));
  }
}
