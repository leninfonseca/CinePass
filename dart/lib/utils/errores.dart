import 'dart:async';
import 'dart:io';

import 'package:supabase/supabase.dart';

String mensajeError(Object error) {
  if (error is PostgrestException) {
    switch (error.code) {
      case '23505':
        return 'Registro duplicado o butaca ocupada. ${error.message}';
      case '23001':
      case '23503':
        return 'La operación no es posible por registros relacionados.';
      case '23514':
        return 'Regla de negocio incumplida: ${error.message}';
      case '42501':
        return 'No tienes permiso para esta operación. Comprueba el usuario gestor.';
      case 'P0002':
        return 'El registro solicitado no existe.';
      default:
        return 'Supabase rechazó la operación (código ${error.code ?? 'desconocido'}).';
    }
  }
  if (error is AuthException) {
    return 'No se pudo autenticar el usuario. Revisa las credenciales.';
  }
  if (error is TimeoutException) {
    return 'Tiempo de espera agotado. Si estabas guardando, consulta el listado antes de volver a intentarlo.';
  }
  if (error is SocketException || error is HttpException) {
    return 'Error de conexión. Comprueba Internet y la URL de Supabase.';
  }
  if (error is FormatException) return error.message;
  if (error is ArgumentError) {
    return error.message?.toString() ?? 'Datos inválidos.';
  }
  if (error is StateError) return error.message;
  // No se imprimen URLs, claves ni trazas de las peticiones.
  return 'No se pudo completar la operación (${error.runtimeType}). Comprueba la conexión o el registro de errores de Supabase.';
}
