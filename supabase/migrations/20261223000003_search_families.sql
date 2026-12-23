-- Sprint 2 · US-05 Search for a family
-- The aid distributor cannot read the registry tables. This function gives them
-- only what they need at the distribution point, and no health data.

create extension if not exists pg_trgm with schema extensions;

-- One spelling for names written in different ways: أ إ آ ٱ → ا, ة → ه, ى → ي,
-- without tashkeel or tatweel, and with single spaces.
create or replace function public.normalize_arabic(value text)
returns text
language sql
immutable
strict
parallel safe
as $$
  select trim(regexp_replace(
    translate(lower(value), 'أإآٱةىًٌٍَُِّْـ', 'ااااهي'),
    '\s+', ' ', 'g'));
$$;

-- ID numbers already have the index of their unique constraint.
create index families_head_name_search_idx on public.families
using gin (public.normalize_arabic(head_name) extensions.gin_trgm_ops);

-- 9 digits: the family with exactly this ID number. Otherwise, from 3 letters:
-- every family whose head's name contains them.
create or replace function public.search_families(query text)
returns table (id uuid, head_name text, id_number text, family_size int)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  term text := public.normalize_arabic(coalesce(query, ''));
begin
  if not coalesce(public.current_user_role() in ('admin', 'distributor'), false) then
    raise exception 'only distributors and administrators can search' using errcode = '42501';
  end if;

  if term ~ '^[0-9]{9}$' then
    return query
      select f.id, f.head_name, f.id_number,
             1 + (select count(*)::int from public.family_members m where m.family_id = f.id)
      from public.families f
      where f.id_number = term;
  elsif length(term) >= 3 then
    return query
      select f.id, f.head_name, f.id_number,
             1 + (select count(*)::int from public.family_members m where m.family_id = f.id)
      from public.families f
      where public.normalize_arabic(f.head_name)
            like '%' || regexp_replace(term, '([\\%_])', '\\\1', 'g') || '%'
      order by f.head_name, f.id;
  end if;
end;
$$;

revoke all on function public.search_families(text) from public, anon;
grant execute on function public.search_families(text) to authenticated;
