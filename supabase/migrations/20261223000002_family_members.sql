-- Sprint 2 · US-04 Record family members and special needs
-- The family head is stored in `families`; everybody else is a row here.
-- Health and disability data: only the administrator can read it.

-- The head can have special needs too.
alter table public.families
  add column head_special_needs text[] not null default '{}'
  constraint families_head_special_needs_known
  check (head_special_needs <@ array['elderly', 'disability', 'chronic_illness']);

-- register_family also saves the special needs of the head.
drop function public.register_family(text, text, text);

create or replace function public.register_family(
  new_head_name text,
  new_id_number text,
  new_phone text,
  new_head_special_needs text[] default '{}'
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

  insert into public.families (head_name, id_number, phone, head_special_needs, created_by)
  values (trim(new_head_name), trim(new_id_number), trim(new_phone),
          coalesce(new_head_special_needs, '{}'), auth.uid())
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

revoke all on function public.register_family(text, text, text, text[]) from public, anon;
grant execute on function public.register_family(text, text, text, text[]) to authenticated;

create table public.family_members (
  id             uuid primary key default gen_random_uuid(),
  family_id      uuid        not null references public.families (id) on delete restrict,
  full_name      text        not null check (length(trim(full_name)) > 0),
  date_of_birth  date        not null check (date_of_birth <= current_date),
  gender         text        not null check (gender in ('male', 'female')),
  -- "Infant" is not stored: it follows from the date of birth (see the view).
  special_needs  text[]      not null default '{}'
                 check (special_needs <@ array['elderly', 'disability', 'chronic_illness']),
  created_by     uuid        not null references public.profiles (id) on delete restrict,
  created_at     timestamptz not null default now()
);

comment on table public.family_members is 'Members of a family other than its head, with their special needs.';

create index family_members_family_id_idx on public.family_members (family_id);

alter table public.family_members enable row level security;

create policy "family_members: admin reads all"
on public.family_members for select
to authenticated
using (public.is_admin());

-- Written only through the functions below.
revoke all on public.family_members from anon, authenticated;
grant select on public.family_members to authenticated;

-- security_invoker: both views obey the RLS policies of the person reading.
create view public.family_member_details
with (security_invoker = true)
as
select m.id,
       m.family_id,
       m.full_name,
       m.date_of_birth,
       m.gender,
       m.special_needs,
       m.date_of_birth > (current_date - interval '2 years')::date as is_infant,
       m.created_at
from public.family_members m;

-- Family size counts the head too. A family is vulnerable when the head or a
-- member has a special need, or a member is an infant.
create view public.family_summary
with (security_invoker = true)
as
select f.id,
       f.head_name,
       f.id_number,
       f.phone,
       f.head_special_needs,
       f.created_at,
       1 + count(m.id)::int as family_size,
       cardinality(f.head_special_needs) > 0
         or coalesce(bool_or(m.is_infant or cardinality(m.special_needs) > 0), false) as is_vulnerable
from public.families f
left join public.family_member_details m on m.family_id = f.id
group by f.id;

revoke all on public.family_member_details, public.family_summary from anon, authenticated;
grant select on public.family_member_details, public.family_summary to authenticated;

create or replace function public.add_family_member(
  target_family uuid,
  new_full_name text,
  new_date_of_birth date,
  new_gender text,
  new_special_needs text[]
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  new_id uuid;
begin
  if not public.is_admin() then
    raise exception 'only an administrator can add family members' using errcode = '42501';
  end if;

  insert into public.family_members
    (family_id, full_name, date_of_birth, gender, special_needs, created_by)
  values
    (target_family, trim(new_full_name), new_date_of_birth, new_gender,
     coalesce(new_special_needs, '{}'), auth.uid())
  returning id into new_id;

  return new_id;
end;
$$;

create or replace function public.remove_family_member(target_member uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'only an administrator can remove family members' using errcode = '42501';
  end if;

  delete from public.family_members where id = target_member;
  if not found then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.add_family_member(uuid, text, date, text, text[]) from public, anon;
revoke all on function public.remove_family_member(uuid) from public, anon;
grant execute on function public.add_family_member(uuid, text, date, text, text[]) to authenticated;
grant execute on function public.remove_family_member(uuid) to authenticated;
