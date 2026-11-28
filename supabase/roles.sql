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
