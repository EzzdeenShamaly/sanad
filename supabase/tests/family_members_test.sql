-- pgTAP tests for family members, the summary view and their policies (US-04).
-- Run on the local stack: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(22);

-- Helper: act as a seeded user.
create or replace function pg_temp.act_as(user_id uuid)
returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', user_id, 'role', 'authenticated')::text, true);
end;
$$;

-- Helpers: the test family and one of its members by name.
create or replace function pg_temp.family()
returns uuid language sql as $$ select id from public.families where id_number = '900000001' $$;
create or replace function pg_temp.member(member_name text)
returns uuid language sql as $$ select id from public.family_members where full_name = member_name $$;

-- Administrator.
select pg_temp.act_as('00000000-0000-0000-0000-000000000001');
select public.register_family('أسرة تجريبية', '900000001', '0590000001');

select results_eq(
  $$ select family_size, is_vulnerable from public.family_summary where id_number = '900000001' $$,
  $$ values (1, false) $$, 'a new family has its head only and is not vulnerable');

select lives_ok(
  $$ select public.add_family_member(pg_temp.family(), ' بالغ ', '1990-01-01', 'female', '{}') $$,
  'the administrator adds a member');
select is((select full_name from public.family_members), 'بالغ', 'the name is saved trimmed');
select results_eq(
  $$ select family_size, is_vulnerable from public.family_summary where id_number = '900000001' $$,
  $$ values (2, false) $$, 'the family size is updated');

select public.add_family_member(pg_temp.family(), 'مريض', '1960-01-01', 'male', array['elderly', 'chronic_illness']);
select results_eq(
  $$ select family_size, is_vulnerable from public.family_summary where id_number = '900000001' $$,
  $$ values (3, true) $$, 'a special need makes the family vulnerable');
select lives_ok(
  $$ select public.remove_family_member(pg_temp.member('مريض')) $$, 'the administrator removes a member');
select results_eq(
  $$ select family_size, is_vulnerable from public.family_summary where id_number = '900000001' $$,
  $$ values (2, false) $$, 'size and vulnerability follow the removal');

select public.add_family_member(pg_temp.family(), 'رضيع',
  (current_date - interval '2 years' + interval '1 day')::date, 'male', '{}');
select public.add_family_member(pg_temp.family(), 'طفل',
  (current_date - interval '2 years')::date, 'male', '{}');
select ok((select is_infant from public.family_member_details where full_name = 'رضيع'),
  'a member under 2 years is an infant');
select ok(not (select is_infant from public.family_member_details where full_name = 'طفل'),
  'a member who is 2 years old today is not an infant');
select ok((select is_vulnerable from public.family_summary where id_number = '900000001'),
  'an infant makes the family vulnerable');

select throws_ok(
  $$ select public.add_family_member(pg_temp.family(), 'س', current_date + 1, 'male', '{}') $$,
  '23514', null, 'a date of birth in the future is refused');
select throws_ok(
  $$ select public.add_family_member(pg_temp.family(), 'س', '1990-01-01', 'male', array['other']) $$,
  '23514', null, 'an unknown special need is refused');
select throws_ok(
  $$ select public.add_family_member(gen_random_uuid(), 'س', '1990-01-01', 'male', '{}') $$,
  '23503', null, 'an unknown family is refused');
select throws_ok(
  $$ select public.remove_family_member(gen_random_uuid()) $$,
  'P0002', null, 'removing an unknown member is reported');

select public.register_family('رب أسرة مريض', '900000002', '0590000002', array['chronic_illness']);
select results_eq(
  $$ select family_size, is_vulnerable, head_special_needs from public.family_summary where id_number = '900000002' $$,
  $$ values (1, true, array['chronic_illness']) $$, 'a special need of the head makes the family vulnerable');
select throws_ok(
  $$ select public.register_family('س', '900000003', '0590000003', array['other']) $$,
  '23514', null, 'an unknown special need of the head is refused');

-- Distributor: no health data and no changes.
select pg_temp.act_as('00000000-0000-0000-0000-000000000002');
select is((select count(*)::int from public.family_members), 0, 'a distributor cannot read the members table');
select is((select count(*)::int from public.family_member_details), 0, 'a distributor cannot read special needs in the view');
select is((select count(*)::int from public.family_summary), 0, 'a distributor cannot read the summary view');
select throws_ok(
  $$ select public.add_family_member(gen_random_uuid(), 'س', '1990-01-01', 'male', '{}') $$,
  '42501', null, 'a distributor cannot add a member');
select throws_ok(
  $$ select public.remove_family_member(gen_random_uuid()) $$,
  '42501', null, 'a distributor cannot remove a member');

-- Family head.
select pg_temp.act_as('00000000-0000-0000-0000-000000000003');
select is((select count(*)::int from public.family_member_details), 0, 'a family head cannot read special needs');

select * from finish();
rollback;
