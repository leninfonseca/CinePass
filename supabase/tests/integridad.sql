-- SOLO base efímera con bootstrap.sql, schema.sql, policies.sql y datos_prueba.sql.
-- Las mutaciones se revierten al finalizar. ASSERT detiene las pruebas ante errores.
begin;
insert into auth.users(id) values ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002');
insert into cinepass_privado.gestores(usuario_id) values ('00000000-0000-0000-0000-000000000001');

do $$ begin
  assert (select count(*)=5 from public.peliculas), 'Películas iniciales';
  assert (select count(*)=6 from public.sesiones), 'Sesiones iniciales';
  assert (select count(*)=10 from public.reservas), 'Reservas iniciales';
  assert (select count(*)=22 from public.butacas_reservadas), 'Butacas iniciales';
end $$;

set local role anon;
do $$ begin
  begin
    perform 1 from public.peliculas;
    raise exception 'Anon pudo leer catálogo';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000002',true);
do $$ begin
  assert (select count(*)=0 from public.peliculas), 'Usuario no autorizado con datos';
  begin
    perform public.reservar_butacas(1,'No autorizado',array[11]);
    raise exception 'RPC permitió usuario no autorizado';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000001',true);
do $$
declare
  v_id bigint;
  v_sesion bigint; v_pelicula bigint;
  v_respuesta jsonb; v_stats jsonb; v_antes bigint;
begin
  assert (select count(*)=5 from public.peliculas), 'Gestor no puede consultar catálogo';
  v_stats := public.estadisticas();
  assert (v_stats->>'reservas')::int=10, 'Estadística reservas';
  assert (v_stats->>'ocupadas')::int=22, 'Estadística butacas';
  assert (v_stats->>'aforo')::int=216, 'Aforo agregado sin duplicar filas';
  assert (v_stats->>'ingresos')::numeric=185, 'Ingresos reales';
  assert (v_stats->>'ocupacion')::numeric=10.19, 'Ocupación';
  assert (public.estadisticas(99999,null)->>'ocupadas')::int=0, 'Filtro sin resultados';
  select id into v_pelicula from public.peliculas where titulo='Horizonte de cristal';
  select id into v_sesion from public.sesiones where pelicula_id=v_pelicula order by fecha_hora limit 1;

  -- CRUD de película sin sesiones.
  insert into public.peliculas(titulo,genero,duracion,activa) values ('Prueba CRUD','Drama',90,true) returning id into v_id;
  assert (select duracion=90 from public.peliculas where id=v_id), 'Consulta película';
  update public.peliculas set duracion=100 where id=v_id;
  assert (select duracion=100 from public.peliculas where id=v_id), 'Actualización';
  delete from public.peliculas where id=v_id;
  assert not exists(select 1 from public.peliculas where id=v_id), 'Eliminación';
  begin
    insert into public.peliculas(titulo,genero,duracion) values (' horizonte de CRISTAL ','Drama',90);
    raise exception 'Duplicado no rechazado';
  exception when unique_violation then null;
  end;
  begin
    delete from public.peliculas where id=v_pelicula;
    raise exception 'Eliminación de película relacionada no rechazada';
  exception when foreign_key_violation or restrict_violation then null;
  end;
  begin
    delete from public.sesiones where id=v_sesion;
    raise exception 'Eliminación de sesión con reserva no rechazada';
  exception when foreign_key_violation or restrict_violation then null;
  end;
  begin
    insert into public.reservas(sesion_id,cliente) values (v_sesion,'Intento directo');
    raise exception 'Escritura fuera de RPC no rechazada';
  exception when insufficient_privilege then null;
  end;

  v_respuesta := public.reservar_butacas(v_sesion,'Caso correcto',array[11,12]);
  v_id := (v_respuesta->>'id')::bigint;
  assert (v_respuesta->>'total')::numeric=17, 'Precio de dos butacas';
  assert (select count(*)=2 from public.butacas_reservadas where reserva_id=v_id), 'Inserción atómica';
  v_antes := (select count(*) from public.reservas);
  begin
    perform public.reservar_butacas(v_sesion,'Conflicto',array[11,13]);
    raise exception 'Conflicto no rechazado';
  exception when unique_violation then null;
  end;
  assert (select count(*)=v_antes from public.reservas), 'Conflicto creó reserva parcial';
  assert not exists(select 1 from public.butacas_reservadas where sesion_id=v_sesion and numero=13), 'Conflicto ocupó asiento libre';
  begin
    perform public.reservar_butacas(v_sesion,'Duplicado',array[13,13]);
    raise exception 'Selección duplicada no rechazada';
  exception when check_violation then null;
  end;
  begin
    perform public.reservar_butacas(v_sesion,'Fuera de aforo',array[49]);
    raise exception 'Fuera de aforo no rechazado';
  exception when check_violation then null;
  end;
  begin
    perform public.reservar_butacas(v_sesion,'Vacía',array[]::integer[]);
    raise exception 'Reserva sin butacas no rechazada';
  exception when check_violation then null;
  end;
  -- Precio histórico: 11 conserva 8,50; 13 nueva vale 10,00.
  update public.sesiones set precio=10 where id=v_sesion;
  v_respuesta := public.modificar_reserva(v_id,'Caso modificado',array[11,13]);
  assert (v_respuesta->>'total')::numeric=18.50, 'El precio histórico cambió';
  assert not exists(select 1 from public.butacas_reservadas where sesion_id=v_sesion and numero=12), 'Butaca retirada no liberada';
  perform public.cancelar_reserva(v_id);
  assert not exists(select 1 from public.reservas where id=v_id), 'Reserva no cancelada';
  assert not exists(select 1 from public.butacas_reservadas where sesion_id=v_sesion and numero in (11,13)), 'Butacas no liberadas';
  v_id := (public.reservar_butacas(v_sesion,'Caso límite',array[48])->>'id')::bigint;
  begin
    update public.sesiones set aforo=47 where id=v_sesion;
    raise exception 'Reducción de aforo no rechazada';
  exception when check_violation then null;
  end;
  perform public.cancelar_reserva(v_id);
  update public.sesiones set precio=8.50 where id=v_sesion;
  assert (public.estadisticas()->>'ingresos')::numeric=185, 'Ingresos después de cancelación';
  assert (public.disponibilidad(v_sesion)->>'aforo')::int=48, 'Disponibilidad después de reserva límite';
end $$;
reset role;

-- Fuerza comprobación de los triggers diferidos antes del rollback.
set constraints all immediate;
rollback;
