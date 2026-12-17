-- pgTAP tests for the profiles table and the US-02 admin functions.
-- Run on the local stack: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

-- Helper: act as a seeded user.
create or replace function pg_temp.act_as(user_id uuid)
returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', user_id, 'role', 'authenticated')::text, true);
end;
$$;

-- Distributor: sees only their own profile.
select pg_temp.act_as('00000000-0000-0000-0000-000000000002');
select is((select count(*)::int from public.profiles), 1, 'a distributor reads only their own profile');
select is(public.current_user_role(), 'distributor', 'current_user_role returns the distributor role');
select throws_ok(
  $$ select public.admin_set_role('00000000-0000-0000-0000-000000000003', 'admin') $$,
  '42501', null, 'a distributor cannot change roles');
select throws_ok(
  $$ select public.admin_set_active('00000000-0000-0000-0000-000000000003', false) $$,
  '42501', null, 'a distributor cannot deactivate accounts');
select is((select count(*)::int from public.admin_users), 0, 'a distributor sees nobody in admin_users');

-- Deactivated account: no role at all.
select pg_temp.act_as('00000000-0000-0000-0000-000000000004');
select is(public.current_user_role(), null, 'a deactivated account has no role');

-- Administrator.
select pg_temp.act_as('00000000-0000-0000-0000-000000000001');
select is((select count(*)::int from public.profiles), 4, 'the administrator reads every profile');
select is((select count(*)::int from public.admin_users), 4, 'the administrator sees every account with its email');

select lives_ok(
  $$ select public.admin_set_role('00000000-0000-0000-0000-000000000003', 'distributor') $$,
  'the administrator changes a role');
select is((select role from public.profiles where id = '00000000-0000-0000-0000-000000000003'),
  'distributor', 'the new role is saved');

select lives_ok(
  $$ select public.admin_set_active('00000000-0000-0000-0000-000000000002', false) $$,
  'the administrator deactivates an account');
select throws_ok(
  $$ select public.admin_set_active('00000000-0000-0000-0000-000000000001', false) $$,
  '42501', null, 'the administrator cannot deactivate their own account');

select * from finish();
rollback;
