-- Sprint 2 · US-13 Edit a family record
-- Saves the whole form. A used ID number is refused exactly as in
-- register_family; updated_at is set by the trigger of the table.

create or replace function public.update_family(
  target_family uuid,
  new_head_name text,
  new_id_number text,
  new_phone text,
  new_head_special_needs text[]
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  broken_constraint text;
  registered_to text;
begin
  if not public.is_admin() then
    raise exception 'only an administrator can edit families' using errcode = '42501';
  end if;

  update public.families
  set head_name = trim(new_head_name),
      id_number = trim(new_id_number),
      phone = trim(new_phone),
      head_special_needs = coalesce(new_head_special_needs, '{}')
  where id = target_family;
  if not found then
    raise exception 'family not found' using errcode = 'P0002';
  end if;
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

revoke all on function public.update_family(uuid, text, text, text, text[]) from public, anon;
grant execute on function public.update_family(uuid, text, text, text, text[]) to authenticated;
