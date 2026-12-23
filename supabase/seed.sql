-- Fake test accounts for local development and the demo (never real people).
-- Password of every account: Sanad@2026
-- Loaded by `supabase db reset` on the local stack only.

create extension if not exists pgcrypto;

with accounts (id, email, full_name, role, is_active) as (
  values
    ('00000000-0000-0000-0000-000000000001'::uuid, 'admin@sanad.test',        'مدير تجريبي',       'admin',       true),
    ('00000000-0000-0000-0000-000000000002'::uuid, 'distributor@sanad.test',  'موزّع تجريبي',      'distributor', true),
    ('00000000-0000-0000-0000-000000000003'::uuid, 'family@sanad.test',       'رب أسرة تجريبي',    'family_head', true),
    ('00000000-0000-0000-0000-000000000004'::uuid, 'inactive@sanad.test',     'موزّع موقوف تجريبي', 'distributor', false)
),
new_users as (
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, recovery_token,
    email_change, email_change_token_new
  )
  select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', email,
         crypt('Sanad@2026', gen_salt('bf')),
         now(), '{"provider":"email","providers":["email"]}', '{}',
         now(), now(), '', '', '', ''
  from accounts
  returning id
)
insert into public.profiles (id, full_name, role, is_active)
select a.id, a.full_name, a.role, a.is_active
from accounts a
join new_users u on u.id = a.id;

insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id, u.id::text,
       jsonb_build_object('sub', u.id::text, 'email', u.email),
       'email', now(), now(), now()
from auth.users u
where u.email like '%@sanad.test';

-- 1,100 fake families for the search (US-05). The names are random combinations
-- and the ID numbers start with 000, so they cannot belong to a real person.
insert into public.families (head_name, id_number, phone, created_by)
select (array['أحمد', 'محمد', 'فاطمة', 'إبراهيم', 'آمنة', 'مصطفى', 'هدى', 'خالد', 'سلمى', 'يوسف'])[1 + n % 10]
       || ' ' || (array['علي', 'حسن', 'عمر', 'سعيد', 'محمود', 'عيسى', 'موسى', 'صالح', 'كمال', 'جميل', 'نبيل'])[1 + n / 10 % 11]
       || ' ' || (array['التجريبي', 'النموذجي', 'الافتراضي', 'الوهمي', 'المثالي'])[1 + n / 110 % 5],
       lpad(n::text, 9, '0'),
       '0590' || lpad(n::text, 6, '0'),
       '00000000-0000-0000-0000-000000000001'
from generate_series(1, 1100) as n;
