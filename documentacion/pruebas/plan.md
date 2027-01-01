# Plan de pruebas de entrega (pendiente de ejecutar contra Supabase)

Cada captura deberá mostrar el resultado real, sin credenciales. Los resultados obtenidos y el estado de cada prueba se documentarán tras ejecutarlas. Las pruebas unitarias/locales no sustituyen la evidencia de integración real que exige el enunciado.

| ID | Objetivo | Datos/acción | Resultado esperado | Obtenido en Supabase | Captura / estado |
|---|---|---|---|---|---|
| P01 | Conexión y autenticación | URL y clave publicable, usuario gestor válido | Acceso al menú | Pendiente | Pendiente |
| P02 | Inserción | Película nueva con título único, Drama, 108 min | Alta y fila persistida | Pendiente | Pendiente |
| P03 | Consulta | Buscar el ID generado de P02 | Detalle correcto | Pendiente | Pendiente |
| P04 | Actualización | Cambiar duración a 110 | Fila actualizada | Pendiente | Pendiente |
| P05 | Eliminación | Eliminar P02 sin sesiones asociadas | Fila eliminada | Pendiente | Pendiente |
| P06 | Búsqueda sin resultados | Título inexistente | Mensaje de lista vacía | Pendiente | Pendiente |
| P07 | Entrada inválida | Duración 0 o fecha 31/02 | Rechazo claro, sin cambios | Pendiente | Pendiente |
| P08 | Error de conexión | Desactivar temporalmente Internet después de iniciar sesión | Error tratado, retorno al menú | Pendiente | Pendiente |
| R01 | Reserva correcta | Sesión 48 plazas a 8,50 €, B03/B04 libres | Importe 17,00 €, dos butacas | Pendiente | Pendiente |
| R02 | Reserva incorrecta | B03 ocupada y butaca libre | Rechazo sin insertar parcialmente | Pendiente | Pendiente |
| R03 | Límite del aforo | Última plaza válida 48 y fuera de rango 49 | 48 permitida si libre; 49 rechazada | Pendiente | Pendiente |
| S01 | RLS | Usuario autenticado sin perfil gestor | Acceso a datos y RPC denegado | Pendiente | Pendiente |
| S02 | Precio histórico | Cambiar precio después de reservar; conservar un asiento y añadir otro | Conservación de importe original y nuevo precio solo en butaca nueva | Pendiente | Pendiente |
| S03 | Cancelación | Cancelar reserva y consultar disponibilidad | Butacas liberadas | Pendiente | Pendiente |
| S04 | Concurrencia | Dos clientes intentan reservar la misma plaza de una sesión | Una confirmación; otra falla; una sola fila de butaca | Pendiente | Pendiente |

Pruebas automatizadas: `dart/test/modelos_test.dart` y `supabase/tests/integridad.sql`. El bootstrap solo es para una instancia de pruebas local, nunca para producción.
