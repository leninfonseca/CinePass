import 'dart:convert';
import 'dart:io';

import 'package:supabase/supabase.dart';

class ConfiguracionSupabase {
  final String url;
  final String clavePublicable;

  ConfiguracionSupabase(this.url, this.clavePublicable) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw ArgumentError(
        'SUPABASE_URL debe ser la URL HTTPS raíz del proyecto.',
      );
    }
    bool claveValida = clavePublicable.startsWith('sb_publishable_');
    // Las claves anon antiguas son JWT. Solo se acepta el rol anon.
    if (!claveValida) {
      try {
        final partes = clavePublicable.split('.');
        if (partes.length == 3) {
          final Object? jwt = jsonDecode(
            utf8.decode(base64Url.decode(base64Url.normalize(partes[1]))),
          );
          claveValida = jwt is Map<String, dynamic> && jwt['role'] == 'anon';
        }
      } on FormatException {
        claveValida = false;
      }
    }
    if (!claveValida) {
      throw ArgumentError(
        'Configura una clave publicable o anon. No uses service_role ni claves secretas.',
      );
    }
  }

  factory ConfiguracionSupabase.desdeEntorno([Map<String, String>? entorno]) {
    final vars = entorno ?? Platform.environment;
    final url = vars['SUPABASE_URL']?.trim();
    final clave = vars['SUPABASE_PUBLISHABLE_KEY']?.trim();
    if (url == null || url.isEmpty || clave == null || clave.isEmpty) {
      throw StateError(
        'Define SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY antes de ejecutar CinePass.',
      );
    }
    return ConfiguracionSupabase(url, clave);
  }
}

class SupabaseService {
  final SupabaseClient cliente;
  SupabaseService(ConfiguracionSupabase config)
    : cliente = SupabaseClient(config.url, config.clavePublicable);

  Future<void> iniciarSesion(String email, String password) async {
    final respuesta = await cliente.auth
        .signInWithPassword(email: email.trim(), password: password)
        .timeout(const Duration(seconds: 20));
    if (respuesta.session == null) {
      throw StateError('No se pudo iniciar sesión.');
    }
    // Verifica conexión y permisos del perfil de gestor, no solo el JWT.
    await cliente
        .rpc<Object?>('estadisticas', params: {'p_sesion_id': 0})
        .timeout(const Duration(seconds: 20));
  }

  Future<void> cerrar() async {
    try {
      if (cliente.auth.currentSession != null) {
        await cliente.auth.signOut().timeout(const Duration(seconds: 10));
      }
    } finally {
      await cliente.dispose();
    }
  }
}
