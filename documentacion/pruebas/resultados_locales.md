# Validación técnica local (no equivale a integración en Supabase)

## Entorno y resultado

- SDK Dart 3.14.5, Linux, + paquete supabase 2.16.7.
- `dart analyze`: **No issues found!**
- `dart test --reporter expanded`: **11 pruebas superadas**. Los casos se pueden repetir con `dart/test/modelos_test.dart`.
- PostgreSQL local mediante motor PGlite 0.6.4 (WebAssembly); roles auth/anon/authenticated simulados únicamente para comprobar el esquema.
- Se ejecutaron bootstrap de pruebas, schema.sql, policies.sql, datos_prueba.sql e integridad.sql, todos correctamente.
- Después de revertir la transacción de pruebas: 5 películas, 6 sesiones, 10 reservas, 22 butacas.

## Pruebas Dart superadas

1. Validación y serialización de películas.
2. Deserialización y polimorfismo de Entidad.
3. Sesión: precio en céntimos y fecha UTC.
4. Reserva: duplicados y colección inmutable.
5. Reto: 2 butacas a 8,50 € generan 17,00 €.
6. Reto: butaca ocupada y selección duplicada rechazadas.
7. Reto: aforo límite y precio cero.
8. Recuperación del precio histórico.
9. Estadísticas: ocupación y suma de ingresos.
10. Fecha inexistente e importe con más de dos decimales rechazados.
11. Configuración incompleta o clave secreta rechazada.

## Pruebas de PostgreSQL superadas

- Conteos iniciales y métricas: 10 reservas, 22 ocupadas / 216 plazas, 10,19 % y 185 €.
- Acceso anónimo bloqueado, usuario no autorizado sin acceso y RPC denegada.
- CRUD de película, título duplicado y eliminación con relaciones rechazada.
- Restricción de escritura directa de reservas (solo RPC).
- Creación de reserva de dos butacas; conflicto mixto con una ocupada y una libre sin registros parciales.
- Rechazo de selección duplicada, vacía y fuera de aforo.
- Modificación: conservación de precio anterior y aplicación del precio actual a otra butaca; cancelación y liberación.
- Límite del aforo y rechazo de reducción que dejaría una butaca reservada fuera de rango.
- Integridad al comprobar los triggers diferidos antes de revertir los cambios.

## Limitaciones

Todavía no se ha validado una sesión real de Dart con autenticación y Data API de Supabase. PGlite comprueba SQL, restricciones, transacciones y permisos de PostgreSQL en una instancia local, pero no sustituye una prueba de concurrencia con dos conexiones reales ni comprueba el servicio Auth de Supabase. La prueba concurrente, las capturas y la evidencia de cambios en la nube quedan pendientes.
