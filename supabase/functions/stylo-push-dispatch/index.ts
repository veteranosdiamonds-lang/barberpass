import { createClient } from "npm:@supabase/supabase-js@2.57.4";
import { SignJWT, importPKCS8 } from "npm:jose@6.1.0";

type Delivery = {
  id: string;
  notification_id: string;
  user_id: string;
  token: string;
  title: string;
  body: string;
  notification_type: string;
  booking_id: string | null;
  attempts: number;
};

let cachedAccessToken: string | null = null;
let cachedAccessTokenExpiry = 0;

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "content-type": "application/json", "cache-control": "no-store" },
  });
}

async function getGoogleAccessToken(serviceAccount: Record<string, string>) {
  if (cachedAccessToken && Date.now() < cachedAccessTokenExpiry - 60_000) {
    return cachedAccessToken;
  }

  const privateKey = await importPKCS8(
    serviceAccount.private_key.replace(/\\n/g, "\n"),
    "RS256",
  );
  const now = Math.floor(Date.now() / 1000);
  const assertion = await new SignJWT({
    scope: "https://www.googleapis.com/auth/firebase.messaging",
  })
    .setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(serviceAccount.client_email)
    .setSubject(serviceAccount.client_email)
    .setAudience(serviceAccount.token_uri || "https://oauth2.googleapis.com/token")
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(privateKey);

  const response = await fetch(
    serviceAccount.token_uri || "https://oauth2.googleapis.com/token",
    {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion,
      }),
    },
  );
  const payload = await response.json();
  if (!response.ok || !payload.access_token) {
    throw new Error("Firebase OAuth token exchange failed");
  }

  cachedAccessToken = payload.access_token;
  cachedAccessTokenExpiry = Date.now() + Number(payload.expires_in || 3600) * 1000;
  return cachedAccessToken;
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const dispatchSecret = Deno.env.get("PUSH_DISPATCH_SECRET");
  if (!dispatchSecret || req.headers.get("x-stylo-dispatch-secret") !== dispatchSecret) {
    return json({ error: "Unauthorized" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const firebaseJson = Deno.env.get("FIREBASE_SERVICE_ACCOUNT_JSON");
  if (!supabaseUrl || !serviceRoleKey || !firebaseJson) {
    return json({ error: "Push server configuration is incomplete" }, 503);
  }

  let serviceAccount: Record<string, string>;
  try {
    serviceAccount = JSON.parse(firebaseJson);
  } catch {
    return json({ error: "Firebase service account secret is not valid JSON" }, 503);
  }

  const projectId = serviceAccount.project_id;
  if (!projectId || !serviceAccount.client_email || !serviceAccount.private_key) {
    return json({ error: "Firebase service account is missing required fields" }, 503);
  }

  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  try {
    const { data: remindersCreated, error: reminderError } = await supabase.rpc("dispatch_due_booking_reminders");
    if (reminderError) throw reminderError;

    const accessToken = await getGoogleAccessToken(serviceAccount);
    const { data: pending, error: pendingError } = await supabase
      .from("push_deliveries")
      .select("id,notification_id,user_id,token,title,body,notification_type,booking_id,attempts")
      .eq("status", "pending")
      .order("created_at", { ascending: true })
      .limit(50);

    if (pendingError) throw pendingError;

    let sent = 0;
    let failed = 0;
    let skipped = 0;

    for (const item of (pending || []) as Delivery[]) {
      const { data: claimed, error: claimError } = await supabase
        .from("push_deliveries")
        .update({ status: "processing", attempts: item.attempts + 1 })
        .eq("id", item.id)
        .eq("status", "pending")
        .select("id")
        .maybeSingle();

      if (claimError) throw claimError;
      if (!claimed) {
        skipped++;
        continue;
      }

      const fcmResponse = await fetch(
        `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
        {
          method: "POST",
          headers: {
            authorization: `Bearer ${accessToken}`,
            "content-type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token: item.token,
              notification: { title: item.title, body: item.body },
              data: {
                notification_type: item.notification_type,
                notification_id: item.notification_id,
                ...(item.booking_id ? { booking_id: item.booking_id } : {}),
              },
              android: { priority: "high" },
            },
          }),
        },
      );

      if (fcmResponse.ok) {
        const { error } = await supabase
          .from("push_deliveries")
          .update({ status: "sent", sent_at: new Date().toISOString(), last_error: null })
          .eq("id", item.id);
        if (error) throw error;
        sent++;
        continue;
      }

      const responseText = await fcmResponse.text();
      const isInvalidToken = fcmResponse.status === 404 ||
        responseText.includes("UNREGISTERED") ||
        responseText.includes("INVALID_ARGUMENT");

      if (isInvalidToken) {
        await supabase.from("push_tokens").delete().eq("token", item.token);
      }

      const nextStatus = isInvalidToken || item.attempts + 1 >= 5 ? "failed" : "pending";
      const { error } = await supabase
        .from("push_deliveries")
        .update({
          status: nextStatus,
          last_error: responseText.slice(0, 500),
        })
        .eq("id", item.id);
      if (error) throw error;
      failed++;
    }

    return json({ processed: sent + failed, sent, failed, skipped, remindersCreated: remindersCreated ?? 0 });
  } catch (error) {
    console.error("Stylo push dispatch failed", error);
    return json({ error: "Push dispatch failed" }, 500);
  }
});
