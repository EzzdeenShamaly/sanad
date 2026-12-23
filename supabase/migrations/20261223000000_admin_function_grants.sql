-- Fix for US-02: Supabase grants EXECUTE on new functions directly to anon and
-- authenticated, so "revoke ... from public" alone left admin_insert_profile
-- callable by any account, which could give itself the admin role.

-- For the service role only (the create-user Edge Function).
revoke all on function public.admin_insert_profile(uuid, text, text) from anon, authenticated;

-- These check is_admin() themselves; signed-out visitors have no use for them.
revoke all on function public.admin_set_role(uuid, text) from anon;
revoke all on function public.admin_set_active(uuid, boolean) from anon;
