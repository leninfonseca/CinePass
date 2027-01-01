# Matriz de trazabilidad y casos de uso

Figma se mantiene como **pendiente de validación visual y capturas finales**. El prototipo no ejecuta consultas; las operaciones funcionales se implementan en Dart con la Data API de Supabase.

| Pantalla/acción Figma | Dart | Supabase | Requisitos |
|---|---|---|---|
| Inicio | Menu.iniciar; EstadisticasService.calcularEstadisticas | RPC estadisticas | RF02, RF08 |
| Listado de películas | PeliculaRepository.listar | SELECT, ILIKE, filtros y ORDER | RF02–RF04 |
| Detalle | PeliculaRepository.buscarPorId; SesionRepository.listar(peliculaId) | SELECT con ID; FK pelicula_id | RF02, RF09 |
| Alta / edición | insertar / actualizar de RepositorioTabla | INSERT / UPDATE peliculas y sesiones | RF01 |
| Confirmar eliminación | RepositorioTabla.eliminar | DELETE; FK RESTRICT | RF01 |
| Reserva: inicial | ReservaService.consultarDisponibilidad y calcularImporte | RPC disponibilidad | RF06, RF07 |
| Reserva: confirmar o error | ReservaService.registrarReserva | RPC reservar_butacas, PK sesión+butaca, bloqueo de sesión | RF05–RF07 |
| Modificar / cancelar | ReservaService.modificarReserva; ReservaRepository.eliminar | RPC modificar_reserva / cancelar_reserva | RF05 |
| Estadísticas | EstadisticasService.calcularEstadisticas | RPC estadisticas, agregaciones sobre filas reales | RF08 |
| Carga / error / lista vacía | Menu, _consulta, mensajeError, _mostrar | errores HTTP, SQLSTATE, SELECT vacío | RF02–RF04 |

## Casos de uso para documentar tras la ejecución real

### CU1 — Alta y consulta de película
- Figma: Listado → Nueva película → Guardar → Confirmación.
- Dart: Menú 1 → 4, título único (p. ej. Luz en la órbita), Drama, 108, activa. Después 1 → 2 buscar por título.
- Supabase: verificar fila en peliculas (y su id real).
- Clases: Pelicula, PeliculaRepository, RepositorioTabla, Menu.
- Evidencia: pendiente de ejecutar contra el proyecto Supabase y capturar.

### CU2 — Reserva exclusiva de dos butacas
- Figma: Detalle Horizonte de cristal → Reservar → B03 y B04 → Confirmar.
- Dart: Menú 3 → 4, seleccionar ID real de sesión de 48 plazas a 8,50 €/butaca; nombre ficticio; B03,B04 equivalen a 11,12.
- Resultado esperado con disponibilidad: importe 17,00 €, referencia generada y dos filas en butacas_reservadas.
- Supabase: verificar reserva, dos asientos y sumar importe_aplicado. Repetir con una butaca ya ocupada y otra libre para comprobar rechazo atómico.
- Clases: Reserva, Disponibilidad, ReservaService, ReservaRepository, Menu.
- Evidencia: pendiente de ejecutar contra el proyecto Supabase y capturar.

### CU3 — Estadísticas y desglose
- Figma: Inicio → Estadísticas → filtro de sesión.
- Dart: Menú 4, introducir sesión o día, mostrar reservas, ocupadas/aforo e ingresos.
- Supabase: comparar RPC estadisticas con consultas.sql y datos vigentes (no usar cifras de Figma).
- Clases: EstadisticasService, Estadisticas y EstadisticaSesion.
- Evidencia: pendiente de ejecutar contra el proyecto Supabase y capturar.

## Nota sobre el reto
La representación de 8 columnas usa el código de fila/columna B03, B04 (11, 12). La base de datos usa enteros, admite hasta 500 plazas y no permite reutilizar la combinación sesión + número. La nueva reserva y la modificación son atómicas; la cancelación elimina la reserva y libera las butacas. El importe histórico se conserva para asientos mantenidos en una modificación y las nuevas butacas usan el precio vigente.
