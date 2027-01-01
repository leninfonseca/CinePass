# CinePass

Práctica integradora de Desarrollo de Interfaces de 2.º DAM para la gestión de películas, sesiones de cine y reservas de butacas.

- **Figma:** [prototipo editable](https://www.figma.com/design/UhuiGlIZTFre4hHsyZmWA2), pendiente de validación visual y capturas finales.
- **Dart puro:** aplicación de consola modular con modelos, repositorios, servicios, validación y menú persistente; no utiliza Flutter.
- **Supabase:** PostgreSQL relacional, RLS, RPC transaccionales y estadísticas calculadas con datos persistidos.

## Estructura

- `figma/`: enlace, especificación y carpeta de capturas.
- `dart/`: aplicación, dependencias y pruebas unitarias.
- `supabase/`: SQL de esquema, políticas, datos de prueba y consultas.
- `documentacion/`: requisitos, diagramas, trazabilidad, pruebas y estado del proyecto.

## Instalación en Supabase

Usar un proyecto dedicado a CinePass, preferiblemente nuevo. En **SQL Editor**, ejecutar una sola vez, en este orden:
1. `supabase/schema.sql`
2. `supabase/policies.sql`
3. `supabase/datos_prueba.sql`
4. `supabase/ajustes_despliegue.sql`

**Estado:** estos scripts ya se han aplicado al proyecto CinePass desplegado en Supabase. No volver a ejecutar la carga inicial en ese proyecto; consultar `documentacion/pruebas/resultados_supabase.md`.

La carga inicial crea 5 películas, 6 sesiones, 10 reservas y 22 butacas reservadas. Con esos datos iniciales: aforo total 216, ocupación 10,19 % y 185,00 € de ingresos. Es un conjunto ficticio de pruebas persistido en la base de datos; Dart consulta los datos vigentes.

El proyecto desplegado ya cuenta con un gestor confirmado y autorizado. Para una instalación nueva, desde Authentication → Users, crear un usuario de correo/contraseña para las pruebas. Copiar **su UUID** (no su contraseña) y autorizarlo como gestor desde SQL Editor:

```sql
insert into cinepass_privado.gestores(usuario_id)
values ('UUID_REAL_DEL_USUARIO');
```

La clave publicable por sí sola no concede acceso a las tablas. No dar permisos a usuarios anónimos ni colocar una clave secret/service_role en Dart.

## Ejecutar en Windows (PowerShell)

Instalar el SDK estable de Dart (probado con 3.14.5) y verificar con `dart --version`. Abrir la carpeta raíz del repositorio:

```powershell
cd dart
dart pub get
$env:SUPABASE_URL = "https://TU_PROYECTO.supabase.co"
$env:SUPABASE_PUBLISHABLE_KEY = "sb_publishable_TU_CLAVE"
dart run bin/main.dart
```

Introducir el email y contraseña del gestor al iniciar. Se leen de forma interactiva, sin guardarlos en el repositorio. Usa las credenciales de un usuario de pruebas, no las de la cuenta administradora de Supabase. Se pueden usar también las claves anon heredadas, no claves administrativas. La consola permite escribir `:volver` para cancelar una acción.

## Validación

```powershell
cd dart
dart analyze
dart test
```

La carpeta `supabase/tests/` contiene pruebas SQL para una base **desechable** (roles de autenticación simulados); no ejecutar su bootstrap en el proyecto real. Las excepciones son `permisos_remotos.sql`, que verifica roles sin crear datos, y `gestor_remoto.sql`, que prueba el dataset inicial con el contexto SQL de un gestor real (introducir UUID autorizado). Ambas revierten la transacción; la segunda puede consumir identificadores de secuencia. Los resultados remotos, las limitaciones y el plan de pruebas se documentan en `documentacion/pruebas/`.

## Referencias

- [Instalación del paquete Supabase para Dart](https://supabase.com/docs/reference/dart/installing)
- [Autenticación por contraseña](https://supabase.com/docs/reference/dart/auth-signinwithpassword)
- [Funciones RPC](https://supabase.com/docs/reference/dart/rpc)
- [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
