-- Prueba de permisos en el proyecto desplegado. No crea usuarios ni datos.
-- Ejecutar como administrador. La identidad sintética NO es una sesión Auth real.
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
do $$
begin
  if (select count(*) from public.peliculas) <> 0 then raise exception 'RLS incorrecta: usuario sin autorización ve películas'; end if;
  begin
    perform public.estadisticas();
    raise exception 'RPC de estadísticas permitió un usuario no autorizado';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.reservar_butacas(1,'Prueba sin permiso',array[11,12]);
    raise exception 'RPC de reserva permitió un usuario no autorizado';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
set local role anon;
do $$
begin
  begin
    perform count(*) from public.peliculas;
    raise exception 'El rol anon tiene acceso';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.reservar_butacas(1,'Prueba sin permiso',array[11,12]);
    raise exception 'El rol anon puede ejecutar la RPC';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
select 'Verificación de RLS y RPC denegadas: correcta' as resultado,
       (select count(*) from public.reservas) as reservas,
       (select count(*) from public.butacas_reservadas) as butacas;
rollback;
