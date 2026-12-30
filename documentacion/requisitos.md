# CinePass — análisis y planificación

## Finalidad

Centralizar la gestión de una sala de cine: películas disponibles, sesiones programadas y reservas de butacas. El sistema está dirigido al personal de taquilla y a los responsables de programación, que necesitan conocer la disponibilidad y evitar reservas incompatibles.

## Datos

| Entidad | Información principal |
|---|---|
| Película | Identificador, título, género, duración y estado |
| Sesión | Película asociada, fecha y hora, sala, aforo y precio por butaca |
| Reserva | Sesión, referencia, nombre del cliente y fecha de reserva |
| Butaca reservada | Reserva, sesión, número de butaca e importe aplicado |

## Requisitos funcionales

| Código | Funcionalidad |
|---|---|
| RF01 | Dar de alta, consultar, modificar y eliminar películas y sesiones según sus relaciones. |
| RF02 | Listar y consultar los detalles de películas, sesiones y reservas. |
| RF03 | Buscar películas por título y filtrar sesiones por fecha o película. |
| RF04 | Ordenar los resultados por título, fecha o precio. |
| RF05 | Registrar, consultar, modificar y cancelar reservas. |
| RF06 | Consultar las butacas disponibles en cada sesión. |
| RF07 | Calcular el importe total de una reserva según las butacas seleccionadas. |
| RF08 | Mostrar el número de reservas, la ocupación y los ingresos registrados. |
| RF09 | Consultar las sesiones de una película y las reservas de una sesión. |

## Requisitos no funcionales

- Validar los datos antes de modificar el catálogo o las reservas.
- Mantener la integridad de las relaciones mediante PostgreSQL y evitar reservas concurrentes de la misma butaca.
- Presentar mensajes claros y comprensibles en la interfaz y la consola.
- Configurar el acceso a Supabase sin incluir claves secretas en el código.
- Mantener una correspondencia entre pantallas de Figma, operaciones Dart y datos en Supabase.

## Reglas de negocio

1. Una película puede tener varias sesiones. Cada sesión pertenece a una película.
2. Una sesión tiene una fecha, sala, aforo positivo y precio por butaca no negativo.
3. Una reserva pertenece a una única sesión y contiene una o varias butacas.
4. El número de cada butaca debe estar comprendido entre 1 y el aforo de la sesión.
5. Cada butaca puede reservarse una sola vez por sesión. La reserva de varias butacas debe registrarse de forma indivisible.
6. El total de una reserva es la suma de los importes de sus butacas. El precio registrado se mantiene para conservar los ingresos históricos aunque cambie la tarifa de la sesión.
7. Si se cancela una reserva, se liberan sus butacas. No se eliminan películas o sesiones que tengan reservas asociadas sin resolver esas relaciones.
8. No se puede reducir el aforo de manera que invalide butacas ya reservadas.

## Casos de uso

Actor: gestor de cine (personal de taquilla y programación).

- Gestionar películas.
- Gestionar sesiones.
- Consultar catálogo y reservas.
- Buscar, filtrar y ordenar.
- Registrar reserva.
- Consultar disponibilidad.
- Calcular importe.
- Modificar o cancelar reserva.
- Consultar estadísticas.

Registrar una reserva incluye obligatoriamente consultar la disponibilidad y calcular el importe. La relación UML «include» representa esos casos de uso reutilizables que forman parte necesaria de la operación.

![Diagrama UML de casos de uso](diagrama_casos_uso.png)
