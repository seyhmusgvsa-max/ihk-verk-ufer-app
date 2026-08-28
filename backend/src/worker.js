/**
 * Verkäufer Trainer – license backend.
 *
 * Sells 1 year of app access via a Stripe Payment Link (one-time payment,
 * no subscription). This worker:
 *   - GET  /success?session_id=...  → shown right after Stripe checkout.
 *          Verifies the payment with Stripe, mints a license code the
 *          first time it's seen, and displays it to the buyer.
 *   - POST /webhook                 → optional but recommended backup path.
 *          Stripe calls this itself when a checkout completes, so a code
 *          still gets minted even if the buyer closes the tab before the
 *          success page loads.
 *   - POST /activate  {code}        → called once by the app when the user
 *          enters their code. Returns {valid, expiresAt} so the app can
 *          cache the expiry locally and work fully offline afterwards.
 *
 * See ../SETUP.md for how to configure Stripe + deploy this.
 */

const CODE_ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; // no 0/O/1/I/L
const CODE_LEN = 12;

function json(obj, status = 200, cors = false) {
  const headers = { 'Content-Type': 'application/json; charset=utf-8' };
  if (cors) Object.assign(headers, corsHeaders());
  return new Response(JSON.stringify(obj), { status, headers });
}

function corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  };
}

function html(body, status = 200) {
  return new Response(body, { status, headers: { 'Content-Type': 'text/html; charset=utf-8' } });
}

function escapeHtml(s) {
  return String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

function generateCode() {
  const bytes = crypto.getRandomValues(new Uint8Array(CODE_LEN));
  let out = '';
  for (let i = 0; i < CODE_LEN; i++) out += CODE_ALPHABET[bytes[i] % CODE_ALPHABET.length];
  return out;
}

function formatCode(code) {
  return code.slice(0, 4) + '-' + code.slice(4, 8) + '-' + code.slice(8, 12);
}

function normalizeCode(raw) {
  const c = String(raw || '').toUpperCase().replace(/[^A-Z0-9]/g, '');
  return c.length === CODE_LEN ? c : null;
}

function licenseDays(env) {
  const n = parseInt(env.LICENSE_DAYS, 10);
  return Number.isFinite(n) && n > 0 ? n : 365;
}

async function timingSafeEqual(a, b) {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

async function verifyStripeSignature(payload, sigHeader, secret) {
  if (!sigHeader || !secret) return false;
  const parts = Object.fromEntries(
    sigHeader.split(',').map((p) => {
      const i = p.indexOf('=');
      return [p.slice(0, i), p.slice(i + 1)];
    })
  );
  const timestamp = parts.t;
  const v1 = parts.v1;
  if (!timestamp || !v1) return false;
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  );
  const sigBuf = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(`${timestamp}.${payload}`));
  const expectedHex = [...new Uint8Array(sigBuf)].map((b) => b.toString(16).padStart(2, '0')).join('');
  return timingSafeEqual(expectedHex, v1);
}

/**
 * Looks up (or, the first time, mints) the license code for a Stripe
 * Checkout Session. Safe to call more than once for the same session
 * (from both /success and /webhook) — the second call just returns the
 * already-stored code instead of minting a new one.
 *
 * Returns null if the session doesn't exist or wasn't paid.
 */
async function getOrCreateLicense(sessionId, env) {
  const existingCode = await env.LICENSES.get('sess:' + sessionId);
  if (existingCode) {
    const record = await env.LICENSES.get('lic:' + existingCode, 'json');
    if (record) return { code: existingCode, record };
  }

  const resp = await fetch(`https://api.stripe.com/v1/checkout/sessions/${encodeURIComponent(sessionId)}`, {
    headers: { Authorization: 'Bearer ' + env.STRIPE_SECRET_KEY },
  });
  if (!resp.ok) return null;
  const session = await resp.json();
  if (session.payment_status !== 'paid') return null;

  const code = generateCode();
  const now = Date.now();
  const expiresAt = now + licenseDays(env) * 86400000;
  const record = {
    createdAt: now,
    expiresAt,
    sessionId,
    email: (session.customer_details && session.customer_details.email) || session.customer_email || null,
  };
  await env.LICENSES.put('lic:' + code, JSON.stringify(record));
  await env.LICENSES.put('sess:' + sessionId, code);
  return { code, record };
}

function pageShell(title, bodyHtml) {
  return `<!DOCTYPE html>
<html lang="de"><head><meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>${escapeHtml(title)}</title>
<style>
  body{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;background:#f4f4fb;color:#14121f;margin:0;padding:24px;display:flex;min-height:100vh;align-items:center;justify-content:center;}
  .box{background:#fff;border-radius:16px;padding:32px 28px;max-width:420px;width:100%;box-shadow:0 6px 16px rgba(30,20,80,.09);text-align:center;}
  h1{font-size:19px;margin:0 0 10px;}
  p{font-size:14px;color:#6b7280;line-height:1.6;margin:0 0 16px;}
  .code{font-size:22px;font-weight:800;letter-spacing:2px;background:#eef0ff;color:#4f46e5;border-radius:12px;padding:16px;margin-bottom:16px;word-break:break-all;}
  button{width:100%;padding:14px;border-radius:12px;border:none;background:#4f46e5;color:#fff;font-size:15px;font-weight:700;cursor:pointer;}
  .muted{font-size:12px;color:#9ca3af;margin-top:14px;}
</style></head><body><div class="box">${bodyHtml}</div></body></html>`;
}

function renderCodePage(code, expiresAt) {
  const formatted = formatCode(code);
  const dateStr = new Date(expiresAt).toLocaleDateString('de-DE', { year: 'numeric', month: 'long', day: 'numeric' });
  return pageShell(
    'Dein Freischaltcode',
    `<h1>🎉 Zahlung erfolgreich</h1>
     <p>Gib diesen Code in der App unter „Freischaltung" ein. Er gilt bis <b>${escapeHtml(dateStr)}</b>.</p>
     <div class="code" id="code">${escapeHtml(formatted)}</div>
     <button onclick="navigator.clipboard.writeText('${formatted}').then(()=>{this.textContent='✅ Kopiert!';})">📋 Code kopieren</button>
     <p class="muted">Bewahre diesen Code gut auf — er wird nicht per E-Mail erneut zugeschickt. Bei Verlust wende dich mit deiner Zahlungsbestätigung an den Support.</p>`
  );
}

function renderPendingPage(sessionId) {
  return `<!DOCTYPE html><html lang="de"><head><meta charset="UTF-8">
<meta http-equiv="refresh" content="3">
<title>Zahlung wird verarbeitet…</title>
<style>body{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;background:#f4f4fb;color:#14121f;margin:0;padding:24px;display:flex;min-height:100vh;align-items:center;justify-content:center;}.box{background:#fff;border-radius:16px;padding:32px 28px;max-width:420px;text-align:center;box-shadow:0 6px 16px rgba(30,20,80,.09);}</style>
</head><body><div class="box"><h1>⏳ Zahlung wird verarbeitet…</h1><p>Diese Seite aktualisiert sich automatisch. Bitte warte einen Moment.</p></div></body></html>`;
}

function renderErrorPage(message) {
  return pageShell('Fehler', `<h1>⚠️ Etwas ist schiefgelaufen</h1><p>${escapeHtml(message)}</p>`);
}

async function handleSuccess(request, env) {
  const url = new URL(request.url);
  const sessionId = url.searchParams.get('session_id');
  if (!sessionId) return html(renderErrorPage('Fehlende Sitzungs-ID in der URL.'), 400);
  const result = await getOrCreateLicense(sessionId, env);
  if (!result) return html(renderPendingPage(sessionId));
  return html(renderCodePage(result.code, result.record.expiresAt));
}

async function handleWebhook(request, env) {
  const payload = await request.text();
  const sig = request.headers.get('Stripe-Signature');
  const ok = await verifyStripeSignature(payload, sig, env.STRIPE_WEBHOOK_SECRET);
  if (!ok) return new Response('invalid signature', { status: 400 });
  let event;
  try {
    event = JSON.parse(payload);
  } catch (e) {
    return new Response('bad json', { status: 400 });
  }
  if (event.type === 'checkout.session.completed') {
    const session = event.data.object;
    await getOrCreateLicense(session.id, env);
  }
  return new Response('ok', { status: 200 });
}

async function handleActivate(request, env) {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: corsHeaders() });
  if (request.method !== 'POST') return json({ valid: false, reason: 'method_not_allowed' }, 405, true);

  let body;
  try {
    body = await request.json();
  } catch (e) {
    return json({ valid: false, reason: 'bad_request' }, 400, true);
  }
  const code = normalizeCode(body.code);
  if (!code) return json({ valid: false, reason: 'invalid_format' }, 200, true);

  const record = await env.LICENSES.get('lic:' + code, 'json');
  if (!record) return json({ valid: false, reason: 'not_found' }, 200, true);
  if (Date.now() > record.expiresAt) return json({ valid: false, reason: 'expired', expiresAt: record.expiresAt }, 200, true);
  return json({ valid: true, expiresAt: record.expiresAt }, 200, true);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    try {
      if (url.pathname === '/success' && request.method === 'GET') return await handleSuccess(request, env);
      if (url.pathname === '/webhook' && request.method === 'POST') return await handleWebhook(request, env);
      if (url.pathname === '/activate') return await handleActivate(request, env);
      if (url.pathname === '/') return new Response('Verkäufer Trainer license service is running.', { status: 200 });
      return new Response('Not found', { status: 404 });
    } catch (err) {
      return new Response('Internal error: ' + err.message, { status: 500 });
    }
  },
};
