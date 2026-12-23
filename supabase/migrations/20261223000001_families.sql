-- Sprint 2 · US-03 Register a new family
-- One row per household. The ID number of the family head is unique, so a
-- family cannot be registered twice.

create table public.families (
  id          uuid primary key default gen_random_uuid(),
  head_name   text        not null check (length(trim(head_name)) > 0),
  id_number   text        not null constraint families_id_number_key unique
                          constraint families_id_number_digits check (id_number ~ '^[0-9]{9}$'),
  phone       text        not null check (length(trim(phone)) > 0),
  created_by  uuid        not null references public.profiles (id) on delete restrict,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.families is 'The camp registry: one row per household.';

create trigger families_touch_updated_at
before update on public.families
for each row execute function public.touch_updated_at();

alter table public.families enable row level security;

create policy "families: admin reads all"
on public.families for select
to authenticated
using (public.is_admin());

-- Families are written only through the functions below (security definer),
-- so there are no insert, update or delete policies.
revoke all on public.families from anon, authenticated;
grant select on public.families to authenticated;

-- Registers a family and returns its id. A used ID number is refused with
-- code 23505, and the error detail holds the name of the registered head.
-- The unique constraint decides, so two saves at the same moment are safe.
create or replace function public.register_family(
  new_head_name text,
  new_id_number text,
  new_phone text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  new_id uuid;
  broken_constraint text;
  registered_to text;
begin
  if not public.is_admin() then
    raise exception 'only an administrator can register families' using errcode = '42501';
  end if;

  insert into public.families (head_name, id_number, phone, created_by)
  values (trim(new_head_name), trim(new_id_number), trim(new_phone), auth.uid())
  returning id into new_id;

  return new_id;
exception
  when unique_violation then
    get stacked diagnostics broken_constraint = constraint_name;
    if broken_constraint <> 'families_id_number_key' then
      raise;
    end if;
    select head_name into registered_to
    from public.families
    where id_number = trim(new_id_number);
    raise exception 'this ID number is already registered'
      using errcode = '23505', detail = coalesce(registered_to, '');
end;
$$;

revoke all on function public.register_family(text, text, text) from public, anon;
grant execute on function public.register_family(text, text, text) to authenticated;
