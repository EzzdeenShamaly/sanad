-- pgTAP tests for search_families (US-05), with the 1,100 seeded families.
-- Run on the local stack: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

-- Helper: act as a seeded user.
create or replace function pg_temp.act_as(user_id uuid)
returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', user_id, 'role', 'authenticated')::text, true);
end;
$$;

select is(public.normalize_arabic(' أإآٱ  فاطمة مُصطفى مـحمد '), 'اااا فاطمه مصطفي محمد',
  'different spellings become one');

select pg_temp.act_as('00000000-0000-0000-0000-000000000001');
select ok((select count(*) from public.families) > 1000, 'the registry has more than 1,000 families');
select public.register_family('زكريّا أبو آية', '900000001', '0590000001', array['disability']);
select public.add_family_member(
  (select id from public.families where id_number = '900000001'), 'فرد', '1990-01-01', 'female', '{}');
select public.register_family('زكريا ابو ايه', '900000002', '0590000002');

-- Distributor.
select pg_temp.act_as('00000000-0000-0000-0000-000000000002');
select results_eq(
  $$ select head_name, id_number, family_size from public.search_families('900000001') $$,
  $$ values ('زكريّا أبو آية', '900000001', 2) $$, 'a full ID number finds the family with its size');
select is((select count(*)::int from public.search_families('90000000')), 0, 'part of an ID number finds nothing');
select is((select count(*)::int from public.search_families('999999999')), 0, 'an unknown ID number finds nothing');
select is((select count(*)::int from public.search_families('زكر')), 2, '3 letters find every matching name');
select is((select count(*)::int from public.search_families('أبو آية')), 2, 'hamza and taa marbuta do not matter');
select is((select count(*)::int from public.search_families('ابو ايه')), 2, 'the plain spelling finds the same families');
select is((select count(*)::int from public.search_families('كريا')), 2, 'letters inside the name match');
select is((select count(*)::int from public.search_families('زك')), 0, '2 letters are not searched');
select is((select count(*)::int from public.search_families('%%%')), 0, 'wildcards are ordinary characters');
select is((select count(*)::int from public.search_families(null)), 0, 'an empty search finds nothing');
select performs_ok($$ select * from public.search_families('000000500') $$, 2000,
  'an ID number is found in less than 2 seconds');
select performs_ok($$ select * from public.search_families('فاطمه') $$, 2000,
  'a name is found in less than 2 seconds');
select is((select count(*)::int from public.families), 0, 'the distributor still cannot read the registry');

-- Everybody else.
select pg_temp.act_as('00000000-0000-0000-0000-000000000003');
select throws_ok($$ select * from public.search_families('900000001') $$,
  '42501', null, 'a family head cannot search');
select pg_temp.act_as('00000000-0000-0000-0000-000000000004');
select throws_ok($$ select * from public.search_families('900000001') $$,
  '42501', null, 'a deactivated distributor cannot search');
reset role;
select ok(not has_function_privilege('anon', 'public.search_families(text)', 'execute'), 'a visitor cannot search');

select * from finish();
rollback;
