import 'dart:io';
import 'package:cinepass/menu/menu.dart';
import 'package:cinepass/repositories/pelicula_repository.dart';
import 'package:cinepass/repositories/sesion_repository.dart';
import 'package:cinepass/repositories/reserva_repository.dart';
import 'package:cinepass/services/supabase_service.dart';
import 'package:cinepass/services/reserva_service.dart';
import 'package:cinepass/services/estadisticas_service.dart';
import 'package:cinepass/utils/entrada.dart';
import 'package:cinepass/utils/errores.dart';

Future<void> main() async {
  SupabaseService? servicio;
  final entrada = Entrada();
  try {
    servicio = SupabaseService(ConfiguracionSupabase.desdeEntorno());
    stdout.writeln('CinePass · Conexión con Supabase');
    final email = entrada.texto('Correo del gestor');
    final password = entrada.secreto('Contraseña');
    await servicio.iniciarSesion(email, password);
    stdout.writeln('Conectado y autenticado como gestor.');
    final cliente = servicio.cliente;
    final reservas = ReservaRepository(cliente);
    final menu = Menu(
        peliculas: PeliculaRepository(cliente),
        sesiones: SesionRepository(cliente),
        reservas: reservas,
        reservaService: ReservaService(reservas),
        estadisticas: EstadisticasService(cliente),
        entrada: entrada);
    await menu.iniciar();
  } on FinEntrada {
    stdout.writeln('\nFin de la entrada.');
  } on Volver {
    stdout.writeln('Inicio de sesión cancelado.');
  } catch (e) {
    stderr.writeln('Error: ${mensajeError(e)}');
    exitCode = 1;
  } finally {
    if (servicio != null) {
      try {
        await servicio.cerrar();
      } catch (_) {
        stderr.writeln(
            'No se pudo cerrar la sesión de forma remota. Se cierra la aplicación.');
      }
    }
  }
}
