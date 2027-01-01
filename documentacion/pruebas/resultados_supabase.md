# Validación en Supabase — 1 de enero de 2027

Se ha creado un proyecto dedicado CinePass en la región eu-west-3; Supabase confirmó coste mensual inicial 0 y estado ACTIVE_HEALTHY (PostgreSQL 17). Los datos son ficticios, pero están almacenados en la base remota.

## Migraciones aplicadas

1. cinepass_schema
2. cinepass_policies
3. cinepass_datos_prueba
4. cinepass_refuerzo_privado_indice

## Consulta de verificación del dataset remoto

| Métrica | Valor observado |
|---|---:|
| Películas | 5 |
| Sesiones | 6 |
| Reservas | 10 |
| Butacas reservadas | 22 |
| Aforo total | 216 |
| Ocupación | 10,19 % |
| Ingresos | 185,00 € |
| Butacas fuera del aforo | 0 |
| Reservas sin butacas | 0 |

## Seguridad

- RLS activada en las cuatro tablas públicas y en la tabla privada de gestores.
- Cuatro políticas de acceso públicas restringidas a gestores autorizados.
- Comprobación de permisos via SQL: el rol anon no puede leer películas ni invocar la RPC de reserva; el rol authenticated sin autorización no ve películas y no puede consultar estadísticas ni reservar. Se usó una identidad SQL sintética, no una sesión Auth real.
- Tras las pruebas: 10 reservas y 22 butacas intactas.
- Se añadió un índice de soporte de la FK compuesta de butacas; desapareció el aviso de FK sin índice.
- Avisos restantes: las tres RPC de escritura usan SECURITY DEFINER intencionadamente, comprueban la autorización del gestor y mantienen el acceso directo a tablas de reservas restringido. La tabla privada de gestores no tiene políticas deliberadamente: no se permite el acceso directo de los clientes. Los índices sin uso observado se mantienen por tratarse de una base recién desplegada.

## Pendiente

- Crear y autorizar un usuario real de pruebas mediante Supabase Auth.
- Verificar autenticación y operaciones desde Dart contra la Data API.
- Ejecutar casos de uso completos y prueba concurrente de reserva.
- Capturas reales, validación Figma por el autor, memoria PDF y entrega ZIP.

No se incluyen contraseñas, claves ni identificadores de usuario en el repositorio.
