-- SOLO base de pruebas PostgreSQL vacía (no ejecutar en Supabase).
-- Simula los roles y la función auth.uid() de la plataforma, para comprobar RLS.
create role anon nologin;
create role authenticated nologin;
create schema auth;
create table auth.users(id uuid primary key);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;
$$;
grant usage on schema auth to anon,authenticated;
grant execute on function auth.uid() to anon,authenticated;
