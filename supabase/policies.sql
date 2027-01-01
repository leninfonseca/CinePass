-- Ejecutar después de schema.sql. Solo los gestores expresamente autorizados
-- pueden acceder; el rol anon no obtiene permisos, ni un usuario autenticado cualquiera.
begin;

grant usage on schema cinepass_privado to authenticated;
grant execute on function cinepass_privado.es_gestor(), cinepass_privado.exigir_gestor() to authenticated;
grant select,insert,update,delete on public.peliculas,public.sesiones to authenticated;
grant usage on sequence public.peliculas_id_seq,public.sesiones_id_seq to authenticated;
grant select on public.reservas,public.butacas_reservadas to authenticated;

create policy gestores_peliculas on public.peliculas
for all to authenticated
using ((select cinepass_privado.es_gestor()))
with check ((select cinepass_privado.es_gestor()));
create policy gestores_sesiones on public.sesiones
for all to authenticated
using ((select cinepass_privado.es_gestor()))
with check ((select cinepass_privado.es_gestor()));
create policy gestores_reservas_leer on public.reservas
for select to authenticated using ((select cinepass_privado.es_gestor()));
create policy gestores_butacas_leer on public.butacas_reservadas
for select to authenticated using ((select cinepass_privado.es_gestor()));

-- Las escrituras de reservas solo pueden efectuarse a través de estas RPC.
grant execute on function public.reservar_butacas(bigint,text,integer[]),
  public.modificar_reserva(bigint,text,integer[]), public.cancelar_reserva(bigint),
  public.disponibilidad(bigint), public.estadisticas(bigint,date) to authenticated;
commit;

-- ALTA DE GESTOR (realizar manualmente como administrador tras crear un usuario
-- desde Authentication > Users. Sustituir UUID, NO introducir credenciales en Git):
-- insert into cinepass_privado.gestores(usuario_id) values ('UUID_DEL_USUARIO');
-- La tabla interna no se expone en la Data API.
