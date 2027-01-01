-- CinePass | PostgreSQL/Supabase. Ejecutar una vez en un proyecto nuevo.
-- Orden de instalación: schema.sql -> policies.sql -> datos_prueba.sql.
begin;

create schema if not exists cinepass_privado;
revoke all on schema cinepass_privado from public;

create table cinepass_privado.gestores (
  usuario_id uuid primary key references auth.users(id) on delete cascade
);
revoke all on cinepass_privado.gestores from public, anon, authenticated;

-- Solo usuarios autorizados explícitamente por el administrador.
create function cinepass_privado.es_gestor()
returns boolean language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from cinepass_privado.gestores g where g.usuario_id = (select auth.uid())
  );
$$;

create table public.peliculas (
  id bigint generated always as identity primary key,
  titulo text not null check (char_length(btrim(titulo)) between 1 and 150),
  genero text not null check (char_length(btrim(genero)) between 1 and 60),
  duracion integer not null check (duracion between 1 and 999),
  activa boolean not null default true
);
create unique index peliculas_titulo_unico on public.peliculas(lower(btrim(titulo)));
create index peliculas_genero_estado_idx on public.peliculas(genero, activa);

create table public.sesiones (
  id bigint generated always as identity primary key,
  pelicula_id bigint not null references public.peliculas(id) on delete restrict,
  fecha_hora timestamptz not null check (isfinite(fecha_hora)),
  sala text not null check (char_length(btrim(sala)) between 1 and 60),
  aforo integer not null check (aforo between 1 and 500),
  precio numeric(10,2) not null check (precio between 0 and 99999999.99),
  unique (sala, fecha_hora)
);
create index sesiones_pelicula_fecha_idx on public.sesiones(pelicula_id, fecha_hora);
create index sesiones_fecha_idx on public.sesiones(fecha_hora);

create table public.reservas (
  id bigint generated always as identity primary key,
  sesion_id bigint not null references public.sesiones(id) on delete restrict,
  referencia text generated always as ('RES-' || id::text) stored unique,
  cliente text not null check (char_length(btrim(cliente)) between 1 and 120),
  fecha_reserva timestamptz not null default now(),
  unique (id, sesion_id)
);
create index reservas_sesion_idx on public.reservas(sesion_id);

-- La PK evita la doble reserva incluso con peticiones concurrentes.
-- La FK compuesta evita unir una reserva con una butaca de otra sesión.
create table public.butacas_reservadas (
  sesion_id bigint not null,
  numero integer not null check (numero between 1 and 500),
  reserva_id bigint not null,
  importe_aplicado numeric(10,2) not null check (importe_aplicado between 0 and 99999999.99),
  primary key (sesion_id, numero),
  foreign key (reserva_id, sesion_id)
    references public.reservas(id, sesion_id) on delete cascade
);
create index butacas_reserva_idx on public.butacas_reservadas(reserva_id);

-- Bloquea la sesión durante una inserción y comprueba su aforo.
create function cinepass_privado.validar_butaca()
returns trigger language plpgsql set search_path = '' as $$
declare v_aforo integer;
begin
  if tg_op = 'UPDATE' then
    raise exception 'Las butacas se cambian mediante la función de modificación de reserva' using errcode = '23514';
  end if;
  select s.aforo into v_aforo from public.sesiones s
  where s.id = new.sesion_id for update;
  if not found or new.numero < 1 or new.numero > v_aforo then
    raise exception 'Número de butaca fuera del aforo' using errcode = '23514';
  end if;
  return new;
end;
$$;
create trigger validar_butaca
before insert or update on public.butacas_reservadas
for each row execute function cinepass_privado.validar_butaca();

-- Una actualización de sesión mantiene el bloqueo de la misma fila que
-- las RPC de reserva. No permite invalidar butacas ya ocupadas.
create function cinepass_privado.validar_aforo()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.aforo < old.aforo and exists (
    select 1 from public.butacas_reservadas b
    where b.sesion_id = old.id and b.numero > new.aforo
  ) then
    raise exception 'El nuevo aforo dejaría butacas reservadas fuera de rango' using errcode = '23514';
  end if;
  return new;
end;
$$;
create trigger validar_aforo before update of aforo on public.sesiones
for each row execute function cinepass_privado.validar_aforo();

-- Verificación diferida: una reserva persistida no puede quedar sin asientos,
-- incluso si se ejecuta SQL administrativo fuera de las RPC.
create function cinepass_privado.reserva_con_butacas()
returns trigger language plpgsql set search_path = '' as $$
declare v_id bigint;
begin
  if tg_table_name = 'reservas' then v_id := new.id;
  else v_id := old.reserva_id;
  end if;
  if exists (select 1 from public.reservas r where r.id = v_id)
     and not exists (select 1 from public.butacas_reservadas b where b.reserva_id = v_id) then
    raise exception 'La reserva debe contener al menos una butaca' using errcode = '23514';
  end if;
  return null;
end;
$$;
create constraint trigger reserva_no_vacia
after insert on public.reservas deferrable initially deferred
for each row execute function cinepass_privado.reserva_con_butacas();
create constraint trigger asientos_no_vacios
after delete on public.butacas_reservadas deferrable initially deferred
for each row execute function cinepass_privado.reserva_con_butacas();

create function cinepass_privado.exigir_gestor()
returns void language plpgsql stable set search_path = '' as $$
begin
  if not cinepass_privado.es_gestor() then
    raise exception 'Usuario no autorizado como gestor de CinePass' using errcode = '42501';
  end if;
end;
$$;

create function cinepass_privado.validar_seleccion(p_butacas integer[], p_aforo integer)
returns void language plpgsql immutable set search_path = '' as $$
begin
  if p_butacas is null or cardinality(p_butacas) < 1 or cardinality(p_butacas) > p_aforo
     or array_ndims(p_butacas) <> 1
     or exists (select 1 from unnest(p_butacas) n where n is null or n < 1 or n > p_aforo) then
    raise exception 'Selecciona entre una y el aforo de la sesión, sin valores fuera de rango' using errcode = '23514';
  end if;
  if cardinality(p_butacas) <> (select count(distinct n) from unnest(p_butacas) n) then
    raise exception 'La selección contiene números de butaca repetidos' using errcode = '23514';
  end if;
end;
$$;

create function cinepass_privado.resumen_reserva(p_id bigint)
returns jsonb language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'id', r.id, 'sesion_id', r.sesion_id, 'referencia', r.referencia,
    'cliente', r.cliente, 'fecha_reserva', r.fecha_reserva,
    'butacas', coalesce(jsonb_agg(b.numero order by b.numero) filter (where b.numero is not null), '[]'::jsonb),
    'total', coalesce(sum(b.importe_aplicado), 0)
  )
  from public.reservas r left join public.butacas_reservadas b on b.reserva_id = r.id
  where r.id = p_id group by r.id;
$$;

create function public.reservar_butacas(
  p_sesion_id bigint, p_cliente text, p_butacas integer[]
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_sesion public.sesiones%rowtype;
  v_id bigint;
begin
  perform cinepass_privado.exigir_gestor();
  select * into v_sesion from public.sesiones where id = p_sesion_id for update;
  if not found then raise exception 'Sesión inexistente' using errcode = 'P0002'; end if;
  perform cinepass_privado.validar_seleccion(p_butacas, v_sesion.aforo);
  if p_cliente is null or char_length(btrim(p_cliente)) not between 1 and 120 then
    raise exception 'Nombre de cliente obligatorio (máximo 120 caracteres)' using errcode = '23514';
  end if;
  if exists (select 1 from public.butacas_reservadas b
      where b.sesion_id = p_sesion_id and b.numero = any(p_butacas)) then
    raise exception 'Una o varias butacas ya están ocupadas' using errcode = '23505';
  end if;
  insert into public.reservas(sesion_id, cliente) values (p_sesion_id, btrim(p_cliente)) returning id into v_id;
  insert into public.butacas_reservadas(sesion_id, numero, reserva_id, importe_aplicado)
  select p_sesion_id, n, v_id, v_sesion.precio from unnest(p_butacas) n;
  return cinepass_privado.resumen_reserva(v_id);
end;
$$;

create function public.modificar_reserva(
  p_reserva_id bigint, p_cliente text, p_butacas integer[]
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_sesion_id bigint;
  v_sesion public.sesiones%rowtype;
begin
  perform cinepass_privado.exigir_gestor();
  select sesion_id into v_sesion_id from public.reservas where id = p_reserva_id;
  if not found then raise exception 'Reserva inexistente' using errcode = 'P0002'; end if;
  -- Orden de bloqueos idéntico al de creación y cancelación.
  select * into v_sesion from public.sesiones where id = v_sesion_id for update;
  if not found then raise exception 'Sesión inexistente' using errcode = 'P0002'; end if;
  perform 1 from public.reservas where id = p_reserva_id and sesion_id = v_sesion_id for update;
  if not found then raise exception 'Reserva inexistente' using errcode = 'P0002'; end if;
  perform cinepass_privado.validar_seleccion(p_butacas, v_sesion.aforo);
  if p_cliente is null or char_length(btrim(p_cliente)) not between 1 and 120 then
    raise exception 'Nombre de cliente obligatorio (máximo 120 caracteres)' using errcode = '23514';
  end if;
  if exists (select 1 from public.butacas_reservadas b
      where b.sesion_id = v_sesion_id and b.numero = any(p_butacas)
      and b.reserva_id <> p_reserva_id) then
    raise exception 'Una o varias butacas pertenecen a otra reserva' using errcode = '23505';
  end if;
  delete from public.butacas_reservadas
  where reserva_id = p_reserva_id and not (numero = any(p_butacas));
  -- Conserva el precio original de las butacas que ya formaban parte de la reserva.
  insert into public.butacas_reservadas(sesion_id, numero, reserva_id, importe_aplicado)
  select v_sesion_id, n, p_reserva_id, v_sesion.precio from unnest(p_butacas) n
  where not exists (select 1 from public.butacas_reservadas b where b.sesion_id = v_sesion_id and b.numero = n);
  update public.reservas set cliente = btrim(p_cliente) where id = p_reserva_id;
  return cinepass_privado.resumen_reserva(p_reserva_id);
end;
$$;

create function public.cancelar_reserva(p_reserva_id bigint)
returns bigint language plpgsql security definer set search_path = '' as $$
declare v_sesion_id bigint; v_id bigint;
begin
  perform cinepass_privado.exigir_gestor();
  select sesion_id into v_sesion_id from public.reservas where id = p_reserva_id;
  if not found then raise exception 'Reserva inexistente' using errcode = 'P0002'; end if;
  perform 1 from public.sesiones where id = v_sesion_id for update;
  delete from public.reservas where id = p_reserva_id returning id into v_id;
  if not found then raise exception 'Reserva inexistente' using errcode = 'P0002'; end if;
  return v_id;
end;
$$;

-- Lecturas agregadas mediante SECURITY INVOKER: respetan RLS.
create function public.disponibilidad(p_sesion_id bigint)
returns jsonb language plpgsql stable set search_path = '' as $$
declare v_sesion public.sesiones%rowtype; v_ocupadas jsonb;
begin
  perform cinepass_privado.exigir_gestor();
  select * into v_sesion from public.sesiones where id = p_sesion_id;
  if not found then raise exception 'Sesión inexistente' using errcode = 'P0002'; end if;
  select coalesce(jsonb_agg(numero order by numero), '[]'::jsonb)
  into v_ocupadas from public.butacas_reservadas where sesion_id = p_sesion_id;
  return jsonb_build_object('sesion_id', v_sesion.id, 'aforo', v_sesion.aforo,
    'precio', v_sesion.precio, 'ocupadas', v_ocupadas);
end;
$$;

create function public.estadisticas(
  p_sesion_id bigint default null, p_dia date default null
) returns jsonb language plpgsql stable set search_path = '' as $$
declare v_resultado jsonb;
begin
  perform cinepass_privado.exigir_gestor();
  with por_sesion as (
    select s.id as sesion_id, p.titulo, s.sala, s.fecha_hora, s.aforo,
      count(distinct r.id) as reservas, count(b.numero) as ocupadas,
      coalesce(sum(b.importe_aplicado), 0) as ingresos
    from public.sesiones s join public.peliculas p on p.id=s.pelicula_id
    left join public.reservas r on r.sesion_id=s.id
    left join public.butacas_reservadas b on b.reserva_id=r.id and b.sesion_id=s.id
    where (p_sesion_id is null or s.id=p_sesion_id)
      and (p_dia is null or (s.fecha_hora at time zone 'Europe/Madrid')::date=p_dia)
    group by s.id,p.titulo
  )
  select jsonb_build_object(
    'sesiones', count(*), 'reservas', coalesce(sum(reservas),0),
    'aforo', coalesce(sum(aforo),0), 'ocupadas', coalesce(sum(ocupadas),0),
    'ocupacion', coalesce(round(100.0*sum(ocupadas)/nullif(sum(aforo),0),2),0),
    'ingresos', coalesce(sum(ingresos),0),
    'desglose', coalesce(jsonb_agg(to_jsonb(por_sesion) order by fecha_hora,sesion_id), '[]'::jsonb)
  ) into v_resultado from por_sesion;
  return v_resultado;
end;
$$;

-- RLS y revocaciones se activan en la misma transacción de creación;
-- no hay ventana de exposición antes de ejecutar policies.sql.
alter table public.peliculas enable row level security;
alter table public.sesiones enable row level security;
alter table public.reservas enable row level security;
alter table public.butacas_reservadas enable row level security;
revoke all on public.peliculas,public.sesiones,public.reservas,public.butacas_reservadas from public, anon, authenticated;
revoke all on sequence public.peliculas_id_seq, public.sesiones_id_seq, public.reservas_id_seq from public, anon, authenticated;
revoke all on all functions in schema cinepass_privado from public, anon, authenticated;
revoke all on function public.reservar_butacas(bigint,text,integer[]),
  public.modificar_reserva(bigint,text,integer[]), public.cancelar_reserva(bigint),
  public.disponibilidad(bigint), public.estadisticas(bigint,date) from public, anon, authenticated;
commit;
