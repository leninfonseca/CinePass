import 'dart:io';

import 'validaciones.dart';

class Volver implements Exception {}

class FinEntrada implements Exception {}

class Entrada {
  String texto(String etiqueta, {String? defecto, bool opcional = false}) {
    stdout.write('$etiqueta${defecto == null ? '' : ' [$defecto]'}: ');
    final linea = stdin.readLineSync();
    if (linea == null) throw FinEntrada();
    final valor = linea.trim();
    if (valor == ':volver') throw Volver();
    if (valor.isEmpty && defecto != null) return defecto;
    if (valor.isEmpty && !opcional) {
      throw FormatException('$etiqueta es obligatorio.');
    }
    return valor;
  }

  String secreto(String etiqueta) {
    stdout.write('$etiqueta: ');
    final terminal = stdin.hasTerminal;
    final anterior = terminal ? stdin.echoMode : false;
    try {
      if (terminal) stdin.echoMode = false;
      final linea = stdin.readLineSync();
      if (linea == null) throw FinEntrada();
      if (linea.isEmpty) throw const FormatException('Contraseña obligatoria.');
      return linea;
    } finally {
      if (terminal) {
        stdin.echoMode = anterior;
        stdout.writeln();
      }
    }
  }

  int entero(String etiqueta, {int? defecto, int minimo = 1, int? maximo}) {
    final s = texto(etiqueta, defecto: defecto?.toString());
    final v = int.tryParse(s);
    if (v == null) {
      throw FormatException('$etiqueta debe ser un número entero.');
    }
    return enteroValido(v, etiqueta, minimo, maximo);
  }

  int? enteroOpcional(String etiqueta) {
    final s = texto(etiqueta, opcional: true);
    if (s.isEmpty) return null;
    final v = int.tryParse(s);
    if (v == null) {
      throw FormatException('$etiqueta debe ser un número entero.');
    }
    return enteroValido(v, etiqueta, 1);
  }

  double decimal(String etiqueta, {double? defecto}) {
    final s = texto(etiqueta, defecto: defecto?.toStringAsFixed(2));
    return convertirDecimal(s);
  }

  double? decimalOpcional(String etiqueta) {
    final s = texto(etiqueta, opcional: true);
    return s.isEmpty ? null : convertirDecimal(s);
  }

  bool siNo(String etiqueta, {bool? defecto}) {
    final s = texto(
      '$etiqueta (s/n)',
      defecto: defecto == null
          ? null
          : defecto
          ? 's'
          : 'n',
    ).toLowerCase();
    if (s == 's' || s == 'si' || s == 'sí') return true;
    if (s == 'n' || s == 'no') return false;
    throw const FormatException('Introduce s o n.');
  }

  bool? estadoOpcional() {
    final s = texto(
      'Estado (a=activa, i=inactiva, vacío=todos)',
      opcional: true,
    ).toLowerCase();
    if (s.isEmpty) return null;
    if (s == 'a') return true;
    if (s == 'i') return false;
    throw const FormatException('Estado no reconocido.');
  }

  DateTime fechaHora(String etiqueta, {DateTime? defecto}) =>
      interpretarFechaHora(
        texto(
          '$etiqueta (AAAA-MM-DD HH:MM)',
          defecto: defecto == null ? null : mostrarFechaHora(defecto.toLocal()),
        ),
      );

  String? diaOpcional() {
    final s = texto('Día (AAAA-MM-DD, vacío=todos)', opcional: true);
    if (s.isEmpty) return null;
    interpretarFechaHora('$s 00:00');
    return s;
  }

  List<int> butacas({List<int>? defecto}) {
    final s = texto(
      'Butacas (p. ej. B03,B04 o 11,12)',
      defecto: defecto?.join(','),
    );
    return butacasValidas(s.split(',').map(numeroButaca));
  }
}

double convertirDecimal(String s) {
  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(s)) {
    throw const FormatException(
      'Introduce un importe no negativo con hasta dos decimales.',
    );
  }
  final v = double.parse(s.replaceAll(',', '.'));
  centimosValidos(v);
  return v;
}

/// DateTime.parse admite algunos desbordamientos (31 de febrero, etc.).
/// Se verifica cada componente para rechazar esas fechas.
DateTime interpretarFechaHora(String s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$').firstMatch(s);
  if (m == null) throw const FormatException('Formato de fecha no válido.');
  final partes = List<int>.generate(5, (i) => int.parse(m.group(i + 1)!));
  final fecha = DateTime(partes[0], partes[1], partes[2], partes[3], partes[4]);
  if (fecha.year != partes[0] ||
      fecha.month != partes[1] ||
      fecha.day != partes[2] ||
      fecha.hour != partes[3] ||
      fecha.minute != partes[4]) {
    throw const FormatException('Fecha u hora inexistente.');
  }
  return fecha;
}

String mostrarFechaHora(DateTime d) {
  String z(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${z(d.month)}-${z(d.day)} ${z(d.hour)}:${z(d.minute)}';
}

/// La distribución del prototipo tiene 8 butacas por fila: B03 = 11.
int numeroButaca(String texto) {
  final s = texto.trim().toUpperCase();
  final n = int.tryParse(s);
  if (n != null) return enteroValido(n, 'Butaca', 1, 500);
  final m = RegExp(r'^([A-Z])0?([1-8])$').firstMatch(s);
  if (m == null) throw FormatException('Butaca no reconocida: $texto.');
  return (m.group(1)!.codeUnitAt(0) - 65) * 8 + int.parse(m.group(2)!);
}

String codigoButaca(int n) {
  final fila = (n - 1) ~/ 8;
  if (fila >= 26) return n.toString();
  return '${String.fromCharCode(65 + fila)}${((n - 1) % 8 + 1).toString().padLeft(2, '0')}';
}
