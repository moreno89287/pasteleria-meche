-- Pastelería Meche · tipo de cuenta
-- 1) Correr UNA vez, cuando solo existe la cuenta de la dueña: la vuelve administradora.
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"rol":"admin"}'::jsonb;

-- 2) Cualquier cuenta nueva que crees en Authentication > Users será "general"
--    (no ve Ventas ni Mi marca). No hay que hacer nada más.

-- Para volver administradora otra cuenta más adelante (cambia el correo):
-- update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data,'{}'::jsonb) || '{"rol":"admin"}'::jsonb where email = 'correo@ejemplo.com';
-- Para quitarle lo administradora:
-- update auth.users set raw_app_meta_data = raw_app_meta_data - 'rol' where email = 'correo@ejemplo.com';

-- 3) Candado en la base de datos: solo la cuenta administradora puede cambiar catálogo, capacidad y anticipo.
drop policy if exists personal on public.ajustes;
drop policy if exists ver on public.ajustes;
drop policy if exists admin on public.ajustes;
create policy ver on public.ajustes for select to authenticated using (true);
create policy admin on public.ajustes for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'rol') = 'admin')
  with check ((auth.jwt() -> 'app_metadata' ->> 'rol') = 'admin');
