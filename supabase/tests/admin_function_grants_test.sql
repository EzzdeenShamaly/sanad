-- pgTAP tests: who may call the US-02 admin functions.
-- Run on the local stack: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(6);

select ok(not has_function_privilege('authenticated', 'public.admin_insert_profile(uuid, text, text)', 'execute'),
  'a signed-in user cannot create a profile with a role');
select ok(not has_function_privilege('anon', 'public.admin_insert_profile(uuid, text, text)', 'execute'),
  'a visitor cannot create a profile with a role');
select ok(has_function_privilege('service_role', 'public.admin_insert_profile(uuid, text, text)', 'execute'),
  'the Edge Function can create a profile');
select ok(not has_function_privilege('anon', 'public.admin_set_role(uuid, text)', 'execute'),
  'a visitor cannot call admin_set_role');
select ok(not has_function_privilege('anon', 'public.admin_set_active(uuid, boolean)', 'execute'),
  'a visitor cannot call admin_set_active');
select ok(has_function_privilege('authenticated', 'public.admin_set_role(uuid, text)', 'execute'),
  'the administrator can still call admin_set_role');

select * from finish();
rollback;
