import 'package:cinepass/models/disponibilidad.dart';
import 'package:cinepass/models/entidad.dart';
import 'package:cinepass/models/estadisticas.dart';
import 'package:cinepass/models/pelicula.dart';
import 'package:cinepass/models/reserva.dart';
import 'package:cinepass/models/sesion.dart';
import 'package:cinepass/services/supabase_service.dart';
import 'package:cinepass/utils/entrada.dart';
import 'package:cinepass/utils/validaciones.dart';
import 'package:test/test.dart';

void main() {
  test('Película valida campos y serializa los datos', () {
    final p = Pelicula(titulo: ' Horizonte ', genero: 'Drama', duracion: 112);
    expect(p.titulo, 'Horizonte');
    expect(p.toMap(), {
      'titulo': 'Horizonte',
      'genero': 'Drama',
      'duracion': 112,
      'activa': true
    });
    expect(() => p.titulo = ' ', throwsArgumentError);
    expect(() => p.duracion = 0, throwsArgumentError);
    p.activa = false;
    expect(p.toMap()['activa'], false);
  });

  test('Película fromMap y polimorfismo de Entidad', () {
    final p = Pelicula.fromMap({
      'id': 5,
      'titulo': 'Ecos',
      'genero': 'Drama',
      'duracion': 112,
      'activa': false
    });
    final Entidad e = p;
    expect(e.idRequerido, 5);
    expect(e.descripcion, contains('Inactiva'));
  });

  test('Sesión convierte precio a céntimos y fecha a UTC', () {
    final s = Sesion(
        peliculaId: 1,
        fechaHora: DateTime.parse('2027-01-01T18:30:00+01:00'),
        sala: 'Sala 1',
        aforo: 48,
        precio: 8.50);
    expect(s.precioCentimos, 850);
    expect(s.toMap()['fecha_hora'], '2027-01-01T17:30:00.000Z');
    expect(() => s.precio = -1, throwsArgumentError);
    expect(() => s.precio = 1.001, throwsArgumentError);
    expect(() => s.aforo = 0, throwsArgumentError);
  });

  test('Reserva rechaza butacas repetidas y mantiene lista inmutable', () {
    final r = Reserva(sesionId: 1, cliente: 'Cliente', butacas: [12, 11]);
    expect(r.butacas, [11, 12]);
    expect(() => r.butacas.add(13), throwsUnsupportedError);
    expect(() => r.butacas = [11, 11], throwsArgumentError);
    expect(() => r.butacas = [], throwsArgumentError);
    expect(r.toMap()['sesion_id'], 1);
  });

  test('Reto: reserva correcta (B03+B04 = 17 euros)', () {
    final d = Disponibilidad(
        sesionId: 1, aforo: 48, precioCentimos: 850, ocupadas: [1, 2]);
    expect(numeroButaca('B03'), 11);
    expect(numeroButaca('B04'), 12);
    expect(codigoButaca(11), 'B03');
    expect(d.calcularImporte([11, 12]), 1700);
    expect(d.libres.length, 46);
  });

  test('Reto: ocupada y repetida', () {
    final d = Disponibilidad(
        sesionId: 1, aforo: 48, precioCentimos: 850, ocupadas: [1, 2]);
    expect(() => d.calcularImporte([1, 11]), throwsStateError);
    expect(() => d.calcularImporte([11, 11]), throwsArgumentError);
  });

  test('Reto: límites del aforo y tarifa cero', () {
    final d =
        Disponibilidad(sesionId: 1, aforo: 48, precioCentimos: 0, ocupadas: []);
    expect(d.calcularImporte([48]), 0);
    expect(() => d.calcularImporte([49]), throwsArgumentError);
    expect(() => d.calcularImporte([0]), throwsArgumentError);
  });

  test('Reserva recuperada conserva el importe histórico', () {
    final r = Reserva.fromMap({
      'id': 2,
      'sesion_id': 1,
      'referencia': 'RES-2',
      'cliente': 'Cliente',
      'fecha_reserva': '2027-01-01T15:00:00Z',
      'butacas_reservadas': [
        {'numero': 11, 'importe_aplicado': 8.50},
        {'numero': 13, 'importe_aplicado': 10},
      ]
    });
    expect(r.totalCentimos, 1850);
    expect(euros(r.totalCentimos!), '18,50 €');
  });

  test('Estadísticas usa totales reales y calcula ocupación', () {
    final e = Estadisticas.fromMap({
      'sesiones': 1,
      'reservas': 2,
      'aforo': 48,
      'ocupadas': 4,
      'ingresos': 34,
      'desglose': [
        {
          'sesion_id': 1,
          'titulo': 'Horizonte',
          'sala': 'Sala 1',
          'fecha_hora': '2027-01-01T17:30:00Z',
          'aforo': 48,
          'ocupadas': 4,
          'reservas': 2,
          'ingresos': 34
        }
      ]
    });
    expect(e.ocupacion, closeTo(8.3333, 0.001));
    expect(e.ingresosComprobados, 3400);
  });

  test('Entrada valida fechas reales e importes', () {
    expect(
        () => interpretarFechaHora('2027-02-31 18:30'), throwsFormatException);
    expect(
        () => interpretarFechaHora('2027-01-01 25:00'), throwsFormatException);
    expect(convertirDecimal('8,50'), 8.5);
    expect(() => convertirDecimal('8,555'), throwsFormatException);
  });

  test('La configuración rechaza claves secretas y datos incompletos', () {
    expect(() => ConfiguracionSupabase.desdeEntorno({}), throwsStateError);
    expect(
        () => ConfiguracionSupabase(
            'https://ejemplo.supabase.co', 'sb_secret_NO'),
        throwsArgumentError);
    expect(
        () => ConfiguracionSupabase(
            'http://ejemplo.supabase.co', 'sb_publishable_EJEMPLO'),
        throwsArgumentError);
    expect(
        ConfiguracionSupabase(
                'https://ejemplo.supabase.co', 'sb_publishable_EJEMPLO')
            .url,
        'https://ejemplo.supabase.co');
  });
}
