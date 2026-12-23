-- pgTAP tests for the families table and register_family (US-03).
-- Run on the local stack: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

-- Helper: act as a seeded user.
create or replace function pg_temp.act_as(user_id uuid)
returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', user_id, 'role', 'authenticated')::text, true);
end;
$$;

-- Administrator.
select pg_temp.act_as('00000000-0000-0000-0000-000000000001');
select lives_ok(
  $$ select public.register_family(' أسرة تجريبية ', '900000001', '0590000001') $$,
  'the administrator registers a family');
select results_eq(
  $$ select head_name, phone, created_by from public.families where id_number = '900000001' $$,
  $$ values ('أسرة تجريبية', '0590000001', '00000000-0000-0000-0000-000000000001'::uuid) $$,
  'the family is saved trimmed, with the account that created it');

select throws_ok(
  $$ select public.register_family('أسرة ثانية', '900000001', '0590000002') $$,
  '23505', 'this ID number is already registered', 'a used ID number is refused');
select is(
  (select count(*)::int from public.families where id_number = '900000001'), 1,
  'the family is not saved a second time');

-- The name of the registered head reaches the app in the error detail.
create or replace function pg_temp.duplicate_detail()
returns text language plpgsql as $$
declare
  found_detail text;
begin
  perform public.register_family('أسرة ثانية', '900000001', '0590000002');
  return null;
exception when unique_violation then
  get stacked diagnostics found_detail = pg_exception_detail;
  return found_detail;
end;
$$;
select is(pg_temp.duplicate_detail(), 'أسرة تجريبية', 'the refusal names the registered family head');

select throws_ok(
  $$ select public.register_family('أسرة', '12345678', '0590000003') $$,
  '23514', null, 'an ID number of 8 digits is refused');
select throws_ok(
  $$ select public.register_family('أسرة', '12345678a', '0590000003') $$,
  '23514', null, 'an ID number with a letter is refused');
select throws_ok(
  $$ select public.register_family('  ', '900000002', '0590000003') $$,
  '23514', null, 'an empty name is refused');
select throws_ok(
  $$ insert into public.families (head_name, id_number, phone, created_by)
     values ('أسرة', '900000003', '0590000003', '00000000-0000-0000-0000-000000000001') $$,
  '42501', null, 'nobody writes to the table directly');

-- Distributor.
select pg_temp.act_as('00000000-0000-0000-0000-000000000002');
select throws_ok(
  $$ select public.register_family('أسرة', '900000004', '0590000004') $$,
  '42501', null, 'a distributor cannot register a family');
select is((select count(*)::int from public.families), 0, 'a distributor cannot read the table');

-- Family head.
select pg_temp.act_as('00000000-0000-0000-0000-000000000003');
select throws_ok(
  $$ select public.register_family('أسرة', '900000005', '0590000005') $$,
  '42501', null, 'a family head cannot register a family');
select is((select count(*)::int from public.families), 0, 'a family head cannot read the table');

select * from finish();
rollback;
