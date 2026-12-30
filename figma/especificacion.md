# CinePass — especificación de diseño UX/UI

## Diseño común

El prototipo corresponde a la herramienta de gestión para el personal del cine. Las pantallas comparten una barra de navegación con Inicio, Películas, Sesiones, Reservas y Estadísticas. El contenido emplea una rejilla de 8 px, márgenes de 32 px y componentes reutilizables con Auto Layout para formularios, tarjetas y barras de acciones.

Formato de trabajo: escritorio de 1440 × 900 px. La tipografía Inter separa títulos (28 px), secciones (20 px), texto principal (16 px) y etiquetas (14 px). Cada acción tiene un nombre comprensible; el foco, error y éxito se identifican con texto e iconos, no solo por color.

## Sistema de diseño

| Token | Color | Aplicación |
|---|---|---|
| Primario | #1E293B | Navegación y botones principales con texto blanco |
| Secundario | #334155 | Botones secundarios y texto de apoyo |
| Fondo | #F8FAFC | Superficie general |
| Texto | #0F172A | Títulos y contenido |
| Error | #991B1B | Avisos y texto de error sobre blanco |
| Éxito | #166534 | Confirmaciones sobre blanco |

La paleta prioriza contraste y claridad. El contraste calculado del texto blanco sobre el color primario es 14,63:1 y sobre el secundario 10,35:1; el texto principal sobre el fondo es 17,06:1; error y éxito sobre blanco alcanzan 8,31:1 y 7,13:1. Esas combinaciones satisfacen el objetivo de contraste AAA para texto normal (7:1). El contraste se comprueba por pares y no constituye una certificación de toda la interfaz.

Componentes: botón primario y secundario, campo de texto, selector, tarjeta resumen, fila de tabla, menú lateral, etiqueta de estado, mensaje contextual y diálogo de confirmación. Sus variantes incluyen foco, desactivado y error cuando corresponda.

## Pantallas

| Pantalla | Elementos y operaciones |
|---|---|
| Inicio | Resumen de películas, sesiones, reservas e indicadores de ocupación. Navegación a los módulos. |
| Listado | Catálogo de películas con búsqueda por título, filtros por género y estado, ordenación y acciones para consultar o crear. |
| Detalle | Título, género, duración y estado de la película; listado de sesiones relacionadas con fecha, sala, aforo y precio. Acciones de edición y reserva. |
| Formulario | Alta y edición de película, con título, género, duración y estado; botones Guardar y Cancelar, validación de datos y confirmación de guardado. |
| Estadísticas | Indicadores de reservas, ocupación e ingresos, con desglose por sesión y posibilidad de filtrar. |

## Navegación del prototipo

| Origen | Acción | Destino o estado |
|---|---|---|
| Inicio | Gestionar películas | Listado |
| Listado | Seleccionar película | Detalle |
| Listado | Nueva película | Formulario |
| Detalle | Editar | Formulario |
| Formulario | Guardar | Confirmación y regreso al detalle |
| Formulario | Cancelar | Listado o detalle según origen |
| Detalle | Eliminar | Diálogo de confirmación |
| Confirmación de eliminación | Confirmar | Listado |
| Cualquier pantalla | Inicio | Inicio |
| Inicio | Estadísticas | Estadísticas |

## Estados de interfaz

- Lista vacía: «No hay películas que coincidan con los filtros» y acción para limpiar la búsqueda.
- Carga: indicador y texto «Cargando datos».
- Error de conexión: aviso con explicación y acción Reintentar.
- Registro guardado: confirmación y regreso a los datos del elemento.
- Confirmación de eliminación: detalle de la película seleccionada y acciones Cancelar y Eliminar.

Los datos visibles en el diseño son referencias del prototipo; las operaciones y estadísticas funcionales utilizarán registros de Supabase.
