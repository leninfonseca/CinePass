import 'dart:io';

import '../models/entidad.dart';
import '../models/pelicula.dart';
import '../models/sesion.dart';
import '../models/reserva.dart';
import '../models/disponibilidad.dart';
import '../repositories/pelicula_repository.dart';
import '../repositories/sesion_repository.dart';
import '../repositories/reserva_repository.dart';
import '../services/reserva_service.dart';
import '../services/estadisticas_service.dart';
import '../utils/entrada.dart';
import '../utils/errores.dart';
import '../utils/validaciones.dart';

typedef Accion = Future<void> Function();

class Menu {
  final PeliculaRepository peliculas;
  final SesionRepository sesiones;
  final ReservaRepository reservas;
  final ReservaService reservaService;
  final EstadisticasService estadisticas;
  final Entrada entrada;

  Menu({
    required this.peliculas,
    required this.sesiones,
    required this.reservas,
    required this.reservaService,
    required this.estadisticas,
    Entrada? entrada,
  }) : entrada = entrada ?? Entrada();

  Future<void> iniciar() async {
    stdout.writeln('\nCinePass · Gestión de cine');
    stdout.writeln('Escribe :volver para cancelar cualquier formulario.');
    await _ciclo(
      'Menú principal',
      {
        '1': ('Películas', _peliculas),
        '2': ('Sesiones', _sesiones),
        '3': ('Reservas de butacas', _reservas),
        '4': ('Estadísticas', _estadisticas),
      },
      salida: 'Salir',
      principal: true,
    );
  }

  Future<void> _ciclo(
    String nombre,
    Map<String, (String, Accion)> opciones, {
    String salida = 'Volver',
    bool principal = false,
  }) async {
    while (true) {
      stdout.writeln('\n--- $nombre ---');
      for (final item in opciones.entries) {
        stdout.writeln('${item.key}. ${item.value.$1}');
      }
      stdout.writeln('0. $salida');
      try {
        final opcion = entrada.texto('Opción');
        if (opcion == '0') return;
        final seleccion = opciones[opcion];
        if (seleccion == null) {
          stdout.writeln('Opción no válida.');
          continue;
        }
        await seleccion.$2();
      } on Volver {
        stdout.writeln('Operación cancelada.');
        if (!principal) continue;
      } on FinEntrada {
        rethrow;
      } catch (e) {
        stdout.writeln('Error: ${mensajeError(e)}');
      }
    }
  }

  void _mostrar<T extends Entidad>(List<T> registros) {
    if (registros.isEmpty) {
      stdout.writeln('No hay registros que coincidan con los filtros.');
      return;
    }
    for (final registro in registros) {
      stdout.writeln(registro.descripcion);
    }
    stdout.writeln('Total: ${registros.length}');
  }

  Future<T> _consulta<T>(Future<T> f) => f.timeout(const Duration(seconds: 25));

  Future<void> _peliculas() => _ciclo('Películas', {
    '1': ('Listado', () async => _mostrar(await _consulta(peliculas.listar()))),
    '2': ('Buscar, filtrar y ordenar', _buscarPeliculas),
    '3': (
      'Detalle y sesiones relacionadas',
      () async {
        final p = await _consulta(
          peliculas.buscarPorId(entrada.entero('ID de película')),
        );
        stdout.writeln(p);
        _mostrar(await _consulta(sesiones.listar(peliculaId: p.idRequerido)));
      },
    ),
    '4': (
      'Alta de película',
      () async {
        final p = _datosPelicula();
        if (entrada.siNo('¿Guardar?', defecto: true)) {
          stdout.writeln(
            'Película guardada: ${await _consulta(peliculas.insertar(p))}',
          );
        }
      },
    ),
    '5': (
      'Editar película',
      () async {
        final anterior = await _consulta(
          peliculas.buscarPorId(entrada.entero('ID de película')),
        );
        stdout.writeln(anterior);
        final p = _datosPelicula(anterior);
        if (entrada.siNo('¿Guardar cambios?', defecto: true)) {
          stdout.writeln(
            'Película actualizada: ${await _consulta(peliculas.actualizar(p))}',
          );
        }
      },
    ),
    '6': (
      'Eliminar película',
      () async {
        final p = await _consulta(
          peliculas.buscarPorId(entrada.entero('ID de película')),
        );
        stdout.writeln(p);
        if (entrada.siNo('¿Eliminar definitivamente?', defecto: false)) {
          await _consulta(peliculas.eliminar(p.idRequerido));
          stdout.writeln('Película eliminada.');
        }
      },
    ),
  });

  Pelicula _datosPelicula([Pelicula? anterior]) => Pelicula(
    id: anterior?.id,
    titulo: entrada.texto('Título', defecto: anterior?.titulo),
    genero: entrada.texto('Género', defecto: anterior?.genero),
    duracion: entrada.entero(
      'Duración en minutos',
      defecto: anterior?.duracion,
      maximo: 999,
    ),
    activa: entrada.siNo('Activa', defecto: anterior?.activa ?? true),
  );

  Future<void> _buscarPeliculas() async {
    final titulo = entrada.texto('Título (vacío=todos)', opcional: true);
    final genero = entrada.texto('Género (vacío=todos)', opcional: true);
    final activa = entrada.estadoOpcional();
    final ascendente = entrada.siNo(
      'Orden ascendente por título',
      defecto: true,
    );
    _mostrar(
      await _consulta(
        peliculas.listar(
          titulo: titulo,
          genero: genero,
          activa: activa,
          ascendente: ascendente,
        ),
      ),
    );
  }

  Future<void> _sesiones() => _ciclo('Sesiones', {
    '1': ('Listado', () async => _mostrar(await _consulta(sesiones.listar()))),
    '2': ('Filtrar por película, día, precio y ordenar', _buscarSesiones),
    '3': (
      'Detalle y reservas relacionadas',
      () async {
        final s = await _consulta(
          sesiones.buscarPorId(entrada.entero('ID de sesión')),
        );
        stdout.writeln(s);
        stdout.writeln(await _consulta(peliculas.buscarPorId(s.peliculaId)));
        _mostrar(await _consulta(reservas.listar(sesionId: s.idRequerido)));
      },
    ),
    '4': (
      'Alta de sesión',
      () async {
        final s = _datosSesion();
        await _consulta(peliculas.buscarPorId(s.peliculaId));
        if (entrada.siNo('¿Guardar?', defecto: true)) {
          stdout.writeln(
            'Sesión guardada: ${await _consulta(sesiones.insertar(s))}',
          );
        }
      },
    ),
    '5': (
      'Editar sesión',
      () async {
        final anterior = await _consulta(
          sesiones.buscarPorId(entrada.entero('ID de sesión')),
        );
        stdout.writeln(anterior);
        final s = _datosSesion(anterior);
        await _consulta(peliculas.buscarPorId(s.peliculaId));
        if (entrada.siNo('¿Guardar cambios?', defecto: true)) {
          stdout.writeln(
            'Sesión actualizada: ${await _consulta(sesiones.actualizar(s))}',
          );
        }
      },
    ),
    '6': (
      'Eliminar sesión',
      () async {
        final s = await _consulta(
          sesiones.buscarPorId(entrada.entero('ID de sesión')),
        );
        stdout.writeln(s);
        if (entrada.siNo('¿Eliminar definitivamente?', defecto: false)) {
          await _consulta(sesiones.eliminar(s.idRequerido));
          stdout.writeln('Sesión eliminada.');
        }
      },
    ),
  });

  Sesion _datosSesion([Sesion? anterior]) => Sesion(
    id: anterior?.id,
    peliculaId: entrada.entero('ID de película', defecto: anterior?.peliculaId),
    fechaHora: entrada.fechaHora(
      'Fecha y hora local',
      defecto: anterior?.fechaHora,
    ),
    sala: entrada.texto('Sala', defecto: anterior?.sala),
    aforo: entrada.entero('Aforo', defecto: anterior?.aforo, maximo: 500),
    precio: entrada.decimal('Precio por butaca', defecto: anterior?.precio),
  );

  Future<void> _buscarSesiones() async {
    final pelicula = entrada.enteroOpcional('ID de película (vacío=todas)');
    final dia = entrada.diaOpcional();
    final desde = dia == null ? null : interpretarFechaHora('$dia 00:00');
    final hasta = desde == null
        ? null
        : DateTime(desde.year, desde.month, desde.day + 1);
    final precio = entrada.decimalOpcional('Precio máximo (vacío=todos)');
    final porPrecio = entrada.siNo(
      'Ordenar por precio (n=fecha)',
      defecto: false,
    );
    final asc = entrada.siNo('Ascendente', defecto: true);
    _mostrar(
      await _consulta(
        sesiones.listar(
          peliculaId: pelicula,
          desdeFecha: desde,
          hastaFecha: hasta,
          precioMaximo: precio,
          porPrecio: porPrecio,
          ascendente: asc,
        ),
      ),
    );
  }

  Future<void> _reservas() => _ciclo('Reservas de butacas', {
    '1': (
      'Listado',
      () async {
        final sesion = entrada.enteroOpcional('ID de sesión (vacío=todas)');
        final cliente = entrada.texto(
          'Nombre de cliente (vacío=todos)',
          opcional: true,
        );
        _mostrar(
          await _consulta(reservas.listar(sesionId: sesion, cliente: cliente)),
        );
      },
    ),
    '2': (
      'Detalle de reserva',
      () async {
        final r = await _consulta(
          reservas.buscarPorId(entrada.entero('ID de reserva')),
        );
        stdout.writeln(r);
        stdout.writeln('Butacas: ${r.butacas.map(codigoButaca).join(', ')}');
        stdout.writeln('Fecha: ${r.fechaReserva?.toLocal()}');
      },
    ),
    '3': (
      'Consultar disponibilidad',
      () async {
        final id = entrada.entero('ID de sesión');
        _plano(await _consulta(reservaService.consultarDisponibilidad(id)));
      },
    ),
    '4': ('Nueva reserva', _nuevaReserva),
    '5': ('Modificar reserva', _editarReserva),
    '6': (
      'Cancelar reserva',
      () async {
        final r = await _consulta(
          reservas.buscarPorId(entrada.entero('ID de reserva')),
        );
        stdout.writeln(r);
        if (entrada.siNo(
          '¿Cancelar reserva y liberar sus butacas?',
          defecto: false,
        )) {
          await _consulta(reservas.eliminar(r.idRequerido));
          stdout.writeln('Reserva cancelada. Butacas liberadas.');
        }
      },
    ),
  });

  void _plano(Disponibilidad d, {Set<int> propias = const <int>{}}) {
    stdout.writeln(
      '\nSesión ${d.sesionId} | ${d.libres.length}/${d.aforo} libres | ${euros(d.precioCentimos)} por butaca.',
    );
    stdout.writeln('PANTALLA | L=libre, X=ocupada, P=propia');
    final ocupadas = d.ocupadas;
    for (var n = 1; n <= d.aforo; n++) {
      final estado = propias.contains(n)
          ? 'P'
          : ocupadas.contains(n)
          ? 'X'
          : 'L';
      stdout.write('${codigoButaca(n).padLeft(3)}:$estado  ');
      if (n % 8 == 0 || n == d.aforo) stdout.writeln();
    }
  }

  Future<void> _nuevaReserva() async {
    final id = entrada.entero('ID de sesión');
    final d = await _consulta(reservaService.consultarDisponibilidad(id));
    _plano(d);
    final cliente = entrada.texto('Nombre del cliente');
    final butacas = entrada.butacas();
    final importe = reservaService.calcularImporte(d, butacas);
    stdout.writeln(
      'Selección: ${butacas.map(codigoButaca).join(', ')}. Importe estimado: ${euros(importe)}',
    );
    if (!entrada.siNo('¿Confirmar reserva?', defecto: true)) return;
    final r = await _consulta(
      reservaService.registrarReserva(
        Reserva(sesionId: id, cliente: cliente, butacas: butacas),
      ),
    );
    stdout.writeln('Reserva confirmada: $r');
  }

  Future<void> _editarReserva() async {
    final r = await _consulta(
      reservas.buscarPorId(entrada.entero('ID de reserva')),
    );
    stdout.writeln(r);
    final d = await _consulta(
      reservaService.consultarDisponibilidad(r.sesionId),
    );
    _plano(d, propias: r.butacas.toSet());
    final nueva = Reserva(
      id: r.id,
      sesionId: r.sesionId,
      cliente: entrada.texto('Cliente', defecto: r.cliente),
      butacas: entrada.butacas(defecto: r.butacas),
    );
    stdout.writeln(
      'Las butacas conservadas mantienen su coste original; las añadidas usan el precio vigente.',
    );
    if (entrada.siNo('¿Guardar cambios?', defecto: true)) {
      stdout.writeln(
        'Reserva actualizada: ${await _consulta(reservaService.modificarReserva(nueva))}',
      );
    }
  }

  Future<void> _estadisticas() async {
    final id = entrada.enteroOpcional('ID de sesión (vacío=todas)');
    final dia = entrada.diaOpcional();
    final e = await _consulta(
      estadisticas.calcularEstadisticas(sesionId: id, dia: dia),
    );
    stdout.writeln('\nSesiones: ${e.sesiones} | Reservas: ${e.reservas}');
    stdout.writeln(
      'Ocupación: ${e.ocupacion.toStringAsFixed(2)} % (${e.ocupadas}/${e.aforo})',
    );
    stdout.writeln('Ingresos registrados: ${euros(e.ingresosCentimos)}');
    for (final s in e.desglose) {
      stdout.writeln(
        '${s.sesionId} | ${s.titulo} | ${s.sala} | ${s.reservas} reservas | ${s.ocupacion.toStringAsFixed(2)} % | ${euros(s.ingresosCentimos)}',
      );
    }
    if (e.desglose.isEmpty) {
      stdout.writeln('Sin sesiones para los filtros seleccionados.');
    }
  }
}
