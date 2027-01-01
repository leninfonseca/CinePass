# Estado de CinePass

| Fase | Estado |
|---|---|
| Análisis y planificación | Requisitos y casos de uso preparados. |
| Figma | Diseño navegable preparado; **pendiente de validación por el autor y capturas finales**. |
| Modelo ER y SQL | Modelo y cuatro migraciones desplegados en Supabase; datos iniciales verificados. |
| Dart | Modelos, POO, repositorios, servicios, consultas y menú de consola preparados. |
| Conexión real Dart–Supabase | Proyecto remoto activo y gestor real autorizado; pendiente de probar el inicio de sesión desde Dart. |
| Integración, reto y pruebas | Conteos, RLS y permisos SQL comprobados en Supabase; CRUD y reservas probados con contexto SQL del gestor. Pruebas desde Dart y capturas pendientes. |
| Entrega | Memoria PDF, capturas, revisión y ZIP final pendientes. |

## Decisiones técnicas
- Cuatro tablas de dominio y una tabla privada de gestores (separación autenticación/autorización).
- PostgreSQL guarda los importes exactos como numeric(10,2). Dart utiliza céntimos para cálculos de dinero.
- La RLS deniega el acceso anónimo y a usuarios autenticados que no sean gestores. Las escrituras de reservas se limitan a RPC.
- El precio de la sesión es la tarifa vigente; el precio aplicado a una butaca queda guardado.
- Los datos de prueba son ficticios pero se insertan como registros reales en PostgreSQL. Las cifras de Figma son únicamente referencias visuales.
- Para fechas de estadísticas se utiliza Europe/Madrid; la consola recibe las horas de sesión en la zona horaria local del equipo.

## Comprobaciones locales
El analizador de Dart terminó sin incidencias, se superaron las 11 pruebas unitarias y se ejecutó correctamente el conjunto de pruebas de integridad SQL sobre PostgreSQL local mediante PGlite. Estos resultados no certifican la conexión con Supabase; ver `pruebas/resultados_locales.md`.

## Comprobaciones remotas
Proyecto CinePass activo en Supabase, 43 registros de dominio persistidos, cinco tablas con RLS y prueba de denegación de acceso sin gestor superada. Ver `pruebas/resultados_supabase.md`. Se autorizó un gestor confirmado y se superaron las pruebas SQL de CRUD, reservas, restricciones y estadísticas con rollback. Aún no se ha iniciado sesión desde Dart.
