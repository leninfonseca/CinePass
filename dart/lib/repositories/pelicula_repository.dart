import 'package:supabase/supabase.dart';

import '../models/pelicula.dart';
import '../utils/validaciones.dart';
import 'repositorio.dart';

class PeliculaRepository extends RepositorioTabla<Pelicula> {
  PeliculaRepository(SupabaseClient cliente) : super(cliente, 'peliculas');

  @override
  Pelicula desdeMapa(Map<String, dynamic> datos) => Pelicula.fromMap(datos);

  @override
  Future<List<Pelicula>> listar({
    String? titulo,
    String? genero,
    bool? activa,
    bool ascendente = true,
  }) async {
    final filas = await leerPaginas((desde, hasta) async {
      var consulta = cliente.from(tabla).select();
      if (titulo != null && titulo.trim().isNotEmpty) {
        consulta = consulta.ilike('titulo', patronLike(titulo));
      }
      if (genero != null && genero.trim().isNotEmpty) {
        consulta = consulta.ilike('genero', patronLike(genero));
      }
      if (activa != null) consulta = consulta.eq('activa', activa);
      return await consulta
          .order('titulo', ascending: ascendente)
          .order('id', ascending: true)
          .range(desde, hasta);
    });
    final lista = filas.map(desdeMapa).toList();
    // Ordenación de la colección para presentar los resultados de forma consistente.
    // La consulta ya realiza ORDER BY y desempata por ID para paginar.
    lista.sort((a, b) {
      final comparacion = a.titulo.toLowerCase().compareTo(
        b.titulo.toLowerCase(),
      );
      if (comparacion == 0) return a.idRequerido.compareTo(b.idRequerido);
      return ascendente ? comparacion : -comparacion;
    });
    return lista;
  }
}
