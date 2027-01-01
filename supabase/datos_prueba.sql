-- Dataset ficticio reproducible, para la PRIMERA carga de una base vacía.
-- Cinco películas, seis sesiones, diez reservas y veintidós butacas.
-- Las fechas se construyen a partir del día de carga en Europe/Madrid.
begin;
do $$
declare
  v_horizonte bigint; v_ecos bigint; v_km bigint; v_ciudad bigint; v_cartas bigint;
  s1 bigint; s2 bigint; s3 bigint; s4 bigint; s5 bigint; s6 bigint;
  v_reserva bigint; v_fecha date := (now() at time zone 'Europe/Madrid')::date;
  dato record;
begin
  if exists (select 1 from public.peliculas) or exists (select 1 from public.sesiones) then
    raise exception 'La carga inicial requiere una base sin películas ni sesiones';
  end if;
  insert into public.peliculas(titulo,genero,duracion,activa) values ('Horizonte de cristal','Ciencia ficción',128,true) returning id into v_horizonte;
  insert into public.peliculas(titulo,genero,duracion,activa) values ('Ecos de la marea','Drama',112,true) returning id into v_ecos;
  insert into public.peliculas(titulo,genero,duracion,activa) values ('Kilómetro 17','Suspense',104,true) returning id into v_km;
  insert into public.peliculas(titulo,genero,duracion,activa) values ('La ciudad sin reloj','Aventura',118,true) returning id into v_ciudad;
  insert into public.peliculas(titulo,genero,duracion,activa) values ('Cartas a Saturno','Ciencia ficción',96,false) returning id into v_cartas;
  insert into public.sesiones(pelicula_id,fecha_hora,sala,aforo,precio) values
    (v_horizonte,(v_fecha+time '18:30') at time zone 'Europe/Madrid','Sala 1',48,8.50) returning id into s1;
  insert into public.sesiones(pelicula_id,fecha_hora,sala,aforo,precio) values
    (v_ecos,(v_fecha+time '19:00') at time zone 'Europe/Madrid','Sala 2',32,8.50) returning id into s2;
  insert into public.sesiones(pelicula_id,fecha_hora,sala,aforo,precio) values
    (v_km,(v_fecha+time '20:15') at time zone 'Europe/Madrid','Sala 3',24,7.50) returning id into s3;
  insert into public.sesiones(pelicula_id,fecha_hora,sala,aforo,precio) values
    (v_ciudad,(v_fecha+time '22:00') at time zone 'Europe/Madrid','Sala 2',40,9.00) returning id into s4;
  insert into public.sesiones(pelicula_id,fecha_hora,sala,aforo,precio) values
    (v_horizonte,(v_fecha+time '21:00') at time zone 'Europe/Madrid','Sala 1',48,8.50) returning id into s5;
  insert into public.sesiones(pelicula_id,fecha_hora,sala,aforo,precio) values
    (v_km,(v_fecha+time '22:30') at time zone 'Europe/Madrid','Sala 3',24,7.50) returning id into s6;

  for dato in select * from (values
    (s1,'Cliente 01',array[1,2]), (s1,'Cliente 02',array[7,8]),
    (s1,'Cliente 03',array[9,10]), (s1,'Cliente 04',array[15,19,20]),
    (s2,'Cliente 05',array[1,2]), (s2,'Cliente 06',array[5,6,7]),
    (s3,'Cliente 07',array[2,3]), (s3,'Cliente 08',array[4,5]),
    (s4,'Cliente 09',array[11,12]), (s4,'Cliente 10',array[13,14])
  ) as d(sesion_id,cliente,butacas)
  loop
    insert into public.reservas(sesion_id,cliente) values (dato.sesion_id,dato.cliente) returning id into v_reserva;
    insert into public.butacas_reservadas(sesion_id,numero,reserva_id,importe_aplicado)
    select dato.sesion_id,n,v_reserva,s.precio
    from unnest(dato.butacas) n join public.sesiones s on s.id=dato.sesion_id;
  end loop;
end $$;
commit;
