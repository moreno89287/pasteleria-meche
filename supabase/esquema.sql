-- Pastelería Meche · tablas, seguridad y tiempo real
-- Pégalo completo en Supabase > SQL Editor > New query y dale "Run".
-- Se puede volver a ejecutar sin problema.

create table if not exists public.pedidos (
  folio text primary key,
  data jsonb not null,
  actualizado timestamptz not null default now()
);

create table if not exists public.cotizaciones (
  folio text primary key,
  data jsonb not null,
  actualizado timestamptz not null default now()
);

-- Catálogo y otros ajustes de la pastelería
create table if not exists public.ajustes (
  clave text primary key,
  data jsonb not null,
  actualizado timestamptz not null default now()
);

-- Cola de impresión: cualquier equipo manda el ticket y la PC del mostrador lo imprime
create table if not exists public.impresiones (
  id bigint generated always as identity primary key,
  tipo text not null default 'pedido',
  folio text not null,
  papel int not null default 58,
  creado timestamptz not null default now(),
  impreso timestamptz
);
create index if not exists impresiones_pendientes on public.impresiones (creado) where impreso is null;

-- Fecha de última modificación automática
create or replace function public.tocar_actualizado() returns trigger
language plpgsql set search_path = '' as $$
begin new.actualizado := now(); return new; end $$;

drop trigger if exists t_pedidos on public.pedidos;
create trigger t_pedidos before update on public.pedidos for each row execute function public.tocar_actualizado();
drop trigger if exists t_cotizaciones on public.cotizaciones;
create trigger t_cotizaciones before update on public.cotizaciones for each row execute function public.tocar_actualizado();
drop trigger if exists t_ajustes on public.ajustes;
create trigger t_ajustes before update on public.ajustes for each row execute function public.tocar_actualizado();

-- Seguridad: solo el personal con sesión iniciada puede leer y escribir. Nadie más.
alter table public.pedidos      enable row level security;
alter table public.cotizaciones enable row level security;
alter table public.ajustes      enable row level security;
alter table public.impresiones  enable row level security;

drop policy if exists personal on public.pedidos;
drop policy if exists personal on public.cotizaciones;
drop policy if exists personal on public.ajustes;
drop policy if exists personal on public.impresiones;
create policy personal on public.pedidos      for all to authenticated using (true) with check (true);
create policy personal on public.cotizaciones for all to authenticated using (true) with check (true);
create policy personal on public.ajustes      for all to authenticated using (true) with check (true);
create policy personal on public.impresiones  for all to authenticated using (true) with check (true);

revoke all on public.pedidos, public.cotizaciones, public.ajustes, public.impresiones from anon;
grant select, insert, update, delete on public.pedidos, public.cotizaciones, public.ajustes, public.impresiones to authenticated;

-- Tiempo real: los cambios aparecen al momento en todos los equipos
do $$
declare t text;
begin
  foreach t in array array['pedidos','cotizaciones','ajustes','impresiones'] loop
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

select 'Listo: tablas de Pastelería Meche creadas' as resultado;
