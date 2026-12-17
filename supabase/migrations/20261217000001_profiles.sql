-- Sprint 1 · Story #21 Project setup + US-01 Sign in
-- One profile per Supabase Auth user, holding the role that decides which
-- pages the user may open. Accounts are never deleted: they are deactivated,
-- so the deliveries a distributor recorded stay in the history.

create table public.profiles (
  id          uuid primary key references auth.users (id) on delete restrict,
  full_name   text        not null check (length(trim(full_name)) > 0),
  role        text        not null check (role in ('admin', 'distributor', 'family_head')),
  is_active   boolean     not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.profiles is 'Role and status of every Sanad account.';

-- Keeps updated_at correct on every change.
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_touch_updated_at
before update on public.profiles
for each row execute function public.touch_updated_at();

-- The role of the signed-in user, or null for a deactivated or unknown account.
-- SECURITY DEFINER so the RLS policies below can call it without recursion.
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role
  from public.profiles
  where id = auth.uid()
    and is_active;
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() = 'admin', false);
$$;

revoke all on function public.current_user_role() from public;
revoke all on function public.is_admin() from public;
grant execute on function public.current_user_role() to authenticated;
grant execute on function public.is_admin() to authenticated;

-- Row Level Security: nobody reads or writes a profile unless a policy allows it.
alter table public.profiles enable row level security;

-- Every signed-in user can read their own profile (the app needs the role).
create policy "profiles: read own"
on public.profiles for select
to authenticated
using (id = auth.uid());

-- The administrator can read every profile (the Users page).
create policy "profiles: admin reads all"
on public.profiles for select
to authenticated
using (public.is_admin());

-- Profiles are created, changed and deactivated only through the admin
-- functions of US-02 (security definer), so there are no insert, update or
-- delete policies for normal users.
