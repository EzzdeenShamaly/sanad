-- Sprint 1 · US-02 Create user accounts with roles
-- Changing a role and deactivating an account. Only an active administrator
-- may call these functions. Creating the auth user needs the service key, so
-- it lives in the `create-user` Edge Function, which then calls
-- `admin_insert_profile` below.

create or replace function public.admin_set_role(target uuid, new_role text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'only an administrator can change roles' using errcode = '42501';
  end if;
  if new_role not in ('admin', 'distributor', 'family_head') then
    raise exception 'unknown role: %', new_role using errcode = '22023';
  end if;
  if target = auth.uid() and new_role <> 'admin' then
    raise exception 'an administrator cannot remove their own admin role' using errcode = '42501';
  end if;

  update public.profiles set role = new_role where id = target;
  if not found then
    raise exception 'account not found' using errcode = 'P0002';
  end if;
end;
$$;

create or replace function public.admin_set_active(target uuid, active boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'only an administrator can deactivate accounts' using errcode = '42501';
  end if;
  if target = auth.uid() and not active then
    raise exception 'an administrator cannot deactivate their own account' using errcode = '42501';
  end if;

  update public.profiles set is_active = active where id = target;
  if not found then
    raise exception 'account not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Called by the Edge Function with the service key, after the auth user exists.
create or replace function public.admin_insert_profile(
  target uuid,
  new_full_name text,
  new_role text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (target, trim(new_full_name), new_role);
end;
$$;

revoke all on function public.admin_set_role(uuid, text) from public;
revoke all on function public.admin_set_active(uuid, boolean) from public;
revoke all on function public.admin_insert_profile(uuid, text, text) from public;

grant execute on function public.admin_set_role(uuid, text) to authenticated;
grant execute on function public.admin_set_active(uuid, boolean) to authenticated;
-- admin_insert_profile is for the service role only (the Edge Function).
grant execute on function public.admin_insert_profile(uuid, text, text) to service_role;

-- The Users page reads email from auth.users through this view.
create or replace view public.admin_users
with (security_invoker = false)
as
select p.id,
       u.email,
       p.full_name,
       p.role,
       p.is_active,
       p.created_at
from public.profiles p
join auth.users u on u.id = p.id
where public.is_admin();

revoke all on public.admin_users from public, anon;
grant select on public.admin_users to authenticated;
