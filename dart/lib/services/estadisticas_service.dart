import 'package:supabase/supabase.dart';

import '../models/estadisticas.dart';
import '../utils/validaciones.dart';

class EstadisticasService {
  final SupabaseClient _cliente;
  EstadisticasService(this._cliente);

  Future<Estadisticas> calcularEstadisticas({
    int? sesionId,
    String? dia,
  }) async {
    if (sesionId != null) enteroValido(sesionId, 'Sesión', 1);
    final Object? datos = await _cliente.rpc(
      'estadisticas',
      params: {'p_sesion_id': sesionId, 'p_dia': dia},
    );
    if (datos is! Map<String, dynamic>) {
      throw StateError('Respuesta de estadísticas inválida.');
    }
    final resultado = Estadisticas.fromMap(datos);
    if (resultado.ingresosComprobados != resultado.ingresosCentimos) {
      throw StateError('Los ingresos del desglose no coinciden con el total.');
    }
    return resultado;
  }
}
