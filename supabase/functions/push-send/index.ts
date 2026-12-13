// push-send: sends FCM notifications to device tokens of the given users.
// Called by the database (net.http_post) with the shared x-push-secret.
//
// Env:
//   FIREBASE_SERVICE_ACCOUNT - full service account JSON (GitHub secret on deploy)
//   SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY - injected by Supabase
import { createClient } from 'jsr:@supabase/supabase-js@2';

const FIREBASE_TOKEN_URL = 'https://oauth2.googleapis.com/token';
const FIREBASE_SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';
const FIREBASE_PROJECT = 'abu-sitta';

let cachedToken: { value: string; expiresAt: number } | null = null;

function str2ab(s: string): Uint8Array {
  return new TextEncoder().encode(s);
}

function b64urlJson(obj: unknown): string {
  return btoa(JSON.stringify(obj))
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/, '');
}

function b64urlBytes(bytes: Uint8Array): string {
  let s = '';
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function getAccessToken(sa: Record<string, string>): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (cachedToken && cachedToken.expiresAt > now + 60) return cachedToken.value;
  const header = b64urlJson({ alg: 'RS256', typ: 'JWT' });
  const claim = b64urlJson({
    iss: sa.client_email,
    scope: FIREBASE_SCOPE,
    aud: FIREBASE_TOKEN_URL,
    iat: now,
    exp: now + 3600,
  });
  const pkcs8 = atob(sa.private_key.replace(/-----[^-]+-----/g, '')
    .replace(/\s+/g, ''));
  const keyData = new Uint8Array(pkcs8.length);
  for (let i = 0; i < pkcs8.length; i++) keyData[i] = pkcs8.charCodeAt(i);
  const key = await crypto.subtle.importKey(
    'pkcs8',
    keyData,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const sig = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    str2ab(`${header}.${claim}`),
  );
  const assertion = `${header}.${claim}.${b64urlBytes(new Uint8Array(sig))}`;
  const res = await fetch(FIREBASE_TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  const json = await res.json();
  if (!json.access_token) throw new Error('firebase_token_exchange_failed');
  cachedToken = {
    value: json.access_token as string,
    expiresAt: now + (Number(json.expires_in) || 3600),
  };
  return cachedToken.value;
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') {
    return new Response('method_not_allowed', { status: 405 });
  }
  const secret = Deno.env.get('PUSH_SECRET') ?? '';
  if (secret === '' || req.headers.get('x-push-secret') !== secret) {
    return new Response('forbidden', { status: 403 });
  }

  let payload: {
    user_ids?: string[];
    title?: string;
    body?: string;
    data?: Record<string, string>;
  };
  try {
    payload = await req.json();
  } catch (_) {
    return new Response('bad_json', { status: 400 });
  }

  const userIds = (payload.user_ids ?? []).filter((u) =>
    typeof u === 'string' && u.length > 0
  );
  const title = (payload.title ?? 'أبو سته').toString().slice(0, 120);
  const body = (payload.body ?? '').toString().slice(0, 240);
  const data: Record<string, string> = {};
  for (const [k, v] of Object.entries(payload.data ?? {})) {
    data[k] = String(v);
  }
  if (userIds.length === 0) return Response.json({ sent: 0 });

  const admin = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  );
  const { data: rows, error } = await admin
    .from('device_tokens')
    .select('token')
    .in('user_id', userIds);
  if (error) return Response.json({ error: error.message }, { status: 500 });
  const tokens = (rows ?? []).map((r) => String(r.token)).filter(Boolean);
  if (tokens.length === 0) return Response.json({ sent: 0 });

  const saEnv = Deno.env.get('FIREBASE_SERVICE_ACCOUNT') ?? '';
  if (saEnv === '') return Response.json({ error: 'not_configured' }, { status: 503 });
  let sa: Record<string, string>;
  try {
    sa = JSON.parse(saEnv);
  } catch (_) {
    return Response.json({ error: 'bad_service_account' }, { status: 500 });
  }

  let access: string;
  try {
    access = await getAccessToken(sa);
  } catch (e) {
    return Response.json({ error: String(e) }, { status: 502 });
  }

  const fcmUrl =
    `https://fcm.googleapis.com/v1/projects/${FIREBASE_PROJECT}/messages:send`;
  const invalid: string[] = [];
  let sent = 0;
  await Promise.allSettled(
    tokens.map(async (token) => {
      const res = await fetch(fcmUrl, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${access}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: { token, notification: { title, body }, data },
        }),
      });
      if (res.ok) {
        sent++;
        return;
      }
      const text = await res.text();
      // Unregistered/stale token: remove it so we stop trying.
      if (
        res.status === 404 ||
        text.includes('UNREGISTERED') ||
        text.includes('INVALID_ARGUMENT')
      ) {
        invalid.push(token);
      }
    }),
  );
  if (invalid.length > 0) {
    await admin.from('device_tokens').delete().in('token', invalid);
  }
  return Response.json({ sent, invalid: invalid.length });
});
