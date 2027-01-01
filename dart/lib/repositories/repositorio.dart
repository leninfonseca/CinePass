import 'package:supabase/supabase.dart';

import '../models/entidad.dart';
import '../utils/validaciones.dart';

/// Contrato común de CRUD. Los repositorios de operaciones complejas pueden
/// implementar este contrato mediante funciones transaccionales.
abstract class Repositorio<T extends Entidad> {
  Future<T> insertar(T entidad);
  Future<List<T>> listar();
  Future<T> buscarPorId(int id);
  Future<T> actualizar(T entidad);
  Future<void> eliminar(int id);
}

/// Pagina para evitar el límite por respuesta de PostgREST.
Future<List<Map<String, dynamic>>> leerPaginas(
  Future<List<Map<String, dynamic>>> Function(int desde, int hasta) consulta,
) async {
  const tamanio = 200;
  final filas = <Map<String, dynamic>>[];
  for (var desde = 0; ; desde += tamanio) {
    final pagina = await consulta(desde, desde + tamanio - 1);
    filas.addAll(pagina);
    if (pagina.length < tamanio) return filas;
  }
}

/// CRUD para tablas simples. Los datos se validan en los modelos y en PostgreSQL.
abstract class RepositorioTabla<T extends Entidad> implements Repositorio<T> {
  final SupabaseClient cliente;
  final String tabla;
  RepositorioTabla(this.cliente, this.tabla);

  T desdeMapa(Map<String, dynamic> datos);

  @override
  Future<T> insertar(T entidad) async {
    entidad.validar();
    final fila = await cliente
        .from(tabla)
        .insert(entidad.toMap())
        .select()
        .single();
    return desdeMapa(fila);
  }

  @override
  Future<T> buscarPorId(int id) async {
    enteroValido(id, 'ID', 1);
    final fila = await cliente.from(tabla).select().eq('id', id).maybeSingle();
    if (fila == null) throw StateError('No existe el registro con ID $id.');
    return desdeMapa(fila);
  }

  @override
  Future<T> actualizar(T entidad) async {
    entidad.validar();
    final fila = await cliente
        .from(tabla)
        .update(entidad.toMap())
        .eq('id', entidad.idRequerido)
        .select()
        .maybeSingle();
    if (fila == null) {
      throw StateError('No existe el registro que se quiere modificar.');
    }
    return desdeMapa(fila);
  }

  @override
  Future<void> eliminar(int id) async {
    enteroValido(id, 'ID', 1);
    final fila = await cliente
        .from(tabla)
        .delete()
        .eq('id', id)
        .select('id')
        .maybeSingle();
    if (fila == null) throw StateError('No existe el registro con ID $id.');
  }
}
