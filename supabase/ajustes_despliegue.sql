-- Ejecutar una vez después de datos_prueba.sql.
-- Refuerzo de defensa en profundidad: únicamente el propietario de la tabla
-- y las funciones autorizadas SECURITY DEFINER consultan la lista privada.
begin;
alter table cinepass_privado.gestores enable row level security;
-- Soporte de la FK compuesta para consultas y borrados relacionados.
create index butacas_reserva_sesion_idx on public.butacas_reservadas(reserva_id,sesion_id);
commit;
