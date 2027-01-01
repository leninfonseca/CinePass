-- Consultas de demostración en SQL Editor (lectura; sin modificar datos).
-- 1. Buscar por título.
select * from public.peliculas where titulo ilike '%cristal%' order by titulo;
-- 2. Filtrar por género y estado.
select * from public.peliculas where genero = 'Ciencia ficción' and activa order by titulo;
-- 3. Ordenar sesiones por precio.
select * from public.sesiones order by precio desc, fecha_hora asc;
-- 4. Consultar registros relacionados (películas / sesiones / reservas).
select p.titulo,s.fecha_hora,s.sala,r.referencia,r.cliente,
       count(b.numero) as butacas,coalesce(sum(b.importe_aplicado),0) as total
from public.peliculas p join public.sesiones s on s.pelicula_id=p.id
join public.reservas r on r.sesion_id=s.id
join public.butacas_reservadas b on b.reserva_id=r.id
group by p.titulo,s.fecha_hora,s.sala,r.id order by s.fecha_hora,r.id;
-- 5. Combinar criterios: sesiones del día, película activa y precio máximo.
select s.*,p.titulo from public.sesiones s join public.peliculas p on p.id=s.pelicula_id
where p.activa and p.genero='Ciencia ficción' and s.precio<=9
and (s.fecha_hora at time zone 'Europe/Madrid')::date=(now() at time zone 'Europe/Madrid')::date
order by s.fecha_hora;
-- Tres métricas, obtenidas de registros reales y sin multiplicar el aforo.
with ocupacion as (
 select s.id,s.aforo,count(b.numero) as ocupadas,
        count(distinct r.id) as reservas,coalesce(sum(b.importe_aplicado),0) as ingresos
 from public.sesiones s left join public.reservas r on r.sesion_id=s.id
 left join public.butacas_reservadas b on b.reserva_id=r.id and b.sesion_id=s.id
 group by s.id
)
select coalesce(sum(reservas),0) as reservas,
       coalesce(round(100.0*sum(ocupadas)/nullif(sum(aforo),0),2),0) as ocupacion_pct,
       coalesce(sum(ingresos),0) as ingresos from ocupacion;
