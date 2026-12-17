import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const jsonResponse = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse(405, { error: "Method not allowed." });
  }

  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return jsonResponse(401, { error: "Authentication required." });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    return jsonResponse(500, { error: "Server configuration is incomplete." });
  }

  const token = authorization.slice("Bearer ".length);
  const authClient = createClient(supabaseUrl, anonKey);
  const { data: authData, error: authError } = await authClient.auth.getUser(
    token,
  );
  if (authError || !authData.user) {
    return jsonResponse(401, { error: "Invalid session." });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const { data: systemAdmin, error: accessError } = await adminClient
    .from("system_admins")
    .select("user_id")
    .eq("user_id", authData.user.id)
    .maybeSingle();
  if (accessError) {
    console.error("Could not verify system admin access:", accessError.message);
    return jsonResponse(500, { error: "Could not verify administrator access." });
  }
  if (!systemAdmin) {
    return jsonResponse(403, { error: "System administrator access required." });
  }

  let payload: Record<string, unknown>;
  try {
    payload = await request.json();
  } catch {
    return jsonResponse(400, { error: "A valid JSON body is required." });
  }

  if (payload.action === "list_admins") {
    const { data, error } = await adminClient
      .from("admin_accounts")
      .select("user_id, email, full_name, created_at")
      .eq("created_by", authData.user.id)
      .order("created_at", { ascending: false });
    if (error) {
      console.error("Could not list admin accounts:", error.message);
      return jsonResponse(500, { error: "Could not load admin accounts." });
    }
    return jsonResponse(200, { admins: data });
  }

  if (payload.action !== "create_admin") {
    return jsonResponse(400, { error: "Unsupported action." });
  }

  const email = typeof payload.email === "string"
    ? payload.email.trim().toLowerCase()
    : "";
  const fullName = typeof payload.full_name === "string"
    ? payload.full_name.trim()
    : "";
  const password = typeof payload.password === "string"
    ? payload.password
    : "";
  const confirmPassword = typeof payload.confirm_password === "string"
    ? payload.confirm_password
    : "";
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || !fullName) {
    return jsonResponse(400, { error: "Enter a valid email and full name." });
  }
  if (password.length < 12) {
    return jsonResponse(400, {
      error: "The password must be at least 12 characters.",
    });
  }
  if (password !== confirmPassword) {
    return jsonResponse(400, { error: "The passwords do not match." });
  }

  const { data: createdUser, error: createError } =
    await adminClient.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name: fullName },
    });
  if (createError || !createdUser.user) {
    return jsonResponse(400, {
      error: createError?.message ?? "Could not create the admin account.",
    });
  }

  const { error: insertError } = await adminClient.from("admin_accounts")
    .insert({
      user_id: createdUser.user.id,
      email,
      full_name: fullName,
      created_by: authData.user.id,
    });
  if (insertError) {
    const { error: deleteError } = await adminClient.auth.admin.deleteUser(
      createdUser.user.id,
    );
    if (deleteError) {
      console.error("Failed to roll back new auth user:", deleteError.message);
    }
    console.error("Could not save admin account:", insertError.message);
    return jsonResponse(500, { error: "Could not save the admin account." });
  }

  return jsonResponse(201, {
    admin: {
      user_id: createdUser.user.id,
      email,
      full_name: fullName,
      created_at: new Date().toISOString(),
    },
  });
});
