alter table public.catalog_admins
  drop constraint if exists catalog_admins_username_check;

alter table public.catalog_admins
  add constraint catalog_admins_username_check
  check (username in ('Gonx4', 'onyx', 'ADMIN', 'Guniel'));

do $$
declare
  admin_user_id uuid;
begin
  select id
  into admin_user_id
  from auth.users
  where lower(email) = lower('guniel@w.com');

  if admin_user_id is null then
    raise exception 'No existe guniel@w.com en Supabase Auth. Crea la cuenta antes de asignar el rol.';
  end if;

  insert into public.catalog_admins (user_id, username)
  values (admin_user_id, 'Guniel')
  on conflict (user_id, username) do nothing;
end;
$$;

select a.username, u.email, a.user_id
from public.catalog_admins a
join auth.users u on u.id = a.user_id
where lower(u.email) = lower('guniel@w.com');
