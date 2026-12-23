-- pgTAP tests for update_family (US-13).
-- Run on the local stack: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(11);

-- Helper: act as a seeded user.
create or replace function pg_temp.act_as(user_id uuid)
returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', user_id, 'role', 'authenticated')::text, true);
end;
$$;

-- A record that was last changed long ago (written as the table owner).
insert into public.families (id, head_name, id_number, phone, created_by, updated_at) values
  ('00000000-0000-0000-0000-0000000000f1', 'أسرة أولى', '900000001', '0590000001',
   '00000000-0000-0000-0000-000000000001', '2026-01-01'),
  ('00000000-0000-0000-0000-0000000000f2', 'أسرة ثانية', '900000002', '0590000002',
   '00000000-0000-0000-0000-000000000001', '2026-01-01');

-- Administrator.
select pg_temp.act_as('00000000-0000-0000-0000-000000000001');
select lives_ok(
  $$ select public.update_family('00000000-0000-0000-0000-0000000000f1', 'أسرة أولى', '900000001', ' 0599999999 ', array['elderly']) $$,
  'the administrator edits a family and keeps its ID number');
select results_eq(
  $$ select head_name, id_number, phone, head_special_needs from public.families where id = '00000000-0000-0000-0000-0000000000f1' $$,
  $$ values ('أسرة أولى', '900000001', '0599999999', array['elderly']) $$, 'the new phone number is saved');
select ok(
  (select updated_at > '2026-01-01' from public.families where id = '00000000-0000-0000-0000-0000000000f1'),
  'updated_at is set');
select is(
  (select phone from public.families where id = '00000000-0000-0000-0000-0000000000f2'), '0590000002',
  'other families do not change');

create or replace function pg_temp.duplicate_detail()
returns text language plpgsql as $$
declare
  found_detail text;
begin
  perform public.update_family('00000000-0000-0000-0000-0000000000f1', 'أسرة أولى', '900000002', '0590000000', '{}');
  return null;
exception when unique_violation then
  get stacked diagnostics found_detail = pg_exception_detail;
  return found_detail;
end;
$$;
select is(pg_temp.duplicate_detail(), 'أسرة ثانية', 'the ID number of another family is refused with its name');
select is(
  (select id_number || phone from public.families where id = '00000000-0000-0000-0000-0000000000f1'),
  '9000000010599999999', 'a refused edit changes nothing');
select throws_ok(
  $$ select public.update_family('00000000-0000-0000-0000-0000000000f1', 'أسرة', '123', '0590000000', '{}') $$,
  '23514', null, 'the ID number must still be 9 digits');
select throws_ok(
  $$ select public.update_family(gen_random_uuid(), 'أسرة', '900000003', '0590000000', '{}') $$,
  'P0002', null, 'an unknown family is reported');

-- Everybody else.
select pg_temp.act_as('00000000-0000-0000-0000-000000000002');
select throws_ok(
  $$ select public.update_family('00000000-0000-0000-0000-0000000000f1', 'أسرة', '900000001', '0590000000', '{}') $$,
  '42501', null, 'a distributor cannot edit a family');
select pg_temp.act_as('00000000-0000-0000-0000-000000000003');
select throws_ok(
  $$ select public.update_family('00000000-0000-0000-0000-0000000000f1', 'أسرة', '900000001', '0590000000', '{}') $$,
  '42501', null, 'a family head cannot edit a family');
reset role;
select ok(not has_function_privilege('anon', 'public.update_family(uuid, text, text, text, text[])', 'execute'),
  'a visitor cannot edit a family');

select * from finish();
rollback;
