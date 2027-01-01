import 'package:supabase/supabase.dart';

import '../models/sesion.dart';
import '../utils/validaciones.dart';
import 'repositorio.dart';

class SesionRepository extends RepositorioTabla<Sesion> {
  SesionRepository(SupabaseClient cliente) : super(cliente, 'sesiones');

  @override
  Sesion desdeMapa(Map<String, dynamic> datos) => Sesion.fromMap(datos);

  @override
  Future<List<Sesion>> listar({
    int? peliculaId,
    DateTime? desdeFecha,
    DateTime? hastaFecha,
    num? precioMaximo,
    bool porPrecio = false,
    bool ascendente = true,
  }) async {
    if (peliculaId != null) enteroValido(peliculaId, 'Película', 1);
    if (precioMaximo != null) centimosValidos(precioMaximo);
    if (desdeFecha != null &&
        hastaFecha != null &&
        !hastaFecha.isAfter(desdeFecha)) {
      throw ArgumentError('La fecha final debe ser posterior a la inicial.');
    }
    final filas = await leerPaginas((desde, hasta) async {
      var consulta = cliente.from(tabla).select();
      if (peliculaId != null) consulta = consulta.eq('pelicula_id', peliculaId);
      if (desdeFecha != null) {
        consulta = consulta.gte(
          'fecha_hora',
          desdeFecha.toUtc().toIso8601String(),
        );
      }
      if (hastaFecha != null) {
        consulta = consulta.lt(
          'fecha_hora',
          hastaFecha.toUtc().toIso8601String(),
        );
      }
      if (precioMaximo != null) consulta = consulta.lte('precio', precioMaximo);
      return await consulta
          .order(porPrecio ? 'precio' : 'fecha_hora', ascending: ascendente)
          .order('id', ascending: true)
          .range(desde, hasta);
    });
    return filas.map(desdeMapa).toList();
  }
}
