// Sprint 1 · US-02 Create user accounts with roles
//
// POST { email, password, full_name, role }
// Only an active administrator may call it. The service key stays on the
// server: the Flutter app sends only the signed-in user's token.
//
// Answers:
//   201 { id }                        account created
//   400 { error: "invalid_input" }    missing field or unknown role
//   403 { error: "not_admin" }        caller is not an active administrator
//   409 { error: "email_exists" }     "An account with this email already exists"

import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const ROLES = ["admin", "distributor", "family_head"];

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function reply(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply(405, { error: "method_not_allowed" });

  const url = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  // 1. Is the caller an active administrator? (checked with the caller's own token)
  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: isAdmin, error: roleError } = await caller.rpc("is_admin");
  if (roleError || isAdmin !== true) return reply(403, { error: "not_admin" });

  // 2. Validate the input.
  let input: { email?: string; password?: string; full_name?: string; role?: string };
  try {
    input = await req.json();
  } catch {
    return reply(400, { error: "invalid_input" });
  }
  const email = input.email?.trim().toLowerCase() ?? "";
  const fullName = input.full_name?.trim() ?? "";
  const password = input.password ?? "";
  const role = input.role ?? "";
  if (!email || !fullName || password.length < 8 || !ROLES.includes(role)) {
    return reply(400, { error: "invalid_input" });
  }

  // 3. Create the auth user and its profile with the service key.
  const admin = createClient(url, serviceKey);
  const { data: created, error: createError } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
  });
  if (createError) {
    const message = createError.message.toLowerCase();
    if (createError.status === 422 || message.includes("already")) {
      return reply(409, { error: "email_exists" });
    }
    return reply(500, { error: "server_error" });
  }

  const userId = created.user.id;
  const { error: profileError } = await admin.rpc("admin_insert_profile", {
    target: userId,
    new_full_name: fullName,
    new_role: role,
  });
  if (profileError) {
    // Do not leave an auth user without a profile behind.
    await admin.auth.admin.deleteUser(userId);
    return reply(500, { error: "server_error" });
  }

  return reply(201, { id: userId });
});
