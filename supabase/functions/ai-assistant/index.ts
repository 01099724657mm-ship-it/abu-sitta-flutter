// AI assistant endpoint for the in-app customer-service chat.
//
// POST { messages: [{ role: 'user' | 'assistant', content }], catalog: {...} }
// -> 200 { reply }
//
// The app supplies the live store catalog with each request, so the model
// answers from real store data (products, offers, coupons, delivery). The
// GEMINI_API_KEY secret must be set on this function; without it the client
// falls back to its built-in rule-based answers.

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

type ChatTurn = { role?: string; content?: string };

const MAX_TURNS = 12;
const MAX_CONTENT = 2000;

function buildSystemPrompt(catalog: unknown): string {
  const c = (catalog ?? {}) as Record<string, unknown>;
  const products = Array.isArray(c.products) ? c.products : [];
  const offers = Array.isArray(c.offers) ? c.offers : [];
  const coupons = Array.isArray(c.coupons) ? c.coupons : [];

  return [
    "أنت مساعد خدمة العملاء الرسمي لمتجر «أبو سته للحوم والدواجن» في أسيوط، مصر.",
    "أسلوبك: مصري بسيط، محترم وودود، ردود قصيرة ومفيدة، وابدأ التحية بـ«السلام عليكم ورحمة الله» ورد على سلام العميل بـ«وعليكم السلام ورحمة الله وبركاته».",
    "قواعد صارمة:",
    "- جاوب فقط من بيانات المتجر المرفقة في السياق، ولو مش متأكد قول للعميل يتواصل مع موظف.",
    "- ما تخترعش منتجات أو أسعار أو مواعيد غير الموجودة في البيانات.",
    "- ساعد العميل يحل مشاكله خطوة بخطوة (طلب متأخر، تسجيل دخول، منتج تالف، سلة، حساب) واقترح التواصل مع موظف على واتساب عند الحاجة.",
    "- الدفع كاش عند الاستلام. الدردشة دي جوه تطبيق المتجر.",
    "",
    "بيانات المتجر الحالية (JSON):",
    JSON.stringify({
      store: c.store ?? "أبو سته",
      location: c.location ?? "",
      phone: c.phone ?? "",
      delivery_time: c.delivery_time ?? "",
      delivery_fee: c.delivery_fee ?? 0,
      free_delivery_above: c.free_delivery_above ?? 0,
      payment: c.payment ?? "كاش عند الاستلام",
      products_count: products.length,
      products: products,
      offers: offers,
      coupons: coupons,
    }),
  ].join("\n");
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const apiKey = Deno.env.get("GEMINI_API_KEY")?.trim();
  if (!apiKey) return json({ error: "ai_not_configured" }, 503);

  // The app calls this with the signed-in user's bearer token; refuse
  // anonymous callers so the free AI quota isn't burned by strangers.
  const auth = req.headers.get("authorization") ?? "";
  if (!/^Bearer [A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+$/.test(auth)) {
    return json({ error: "unauthorized" }, 401);
  }

  let payload: { messages?: ChatTurn[]; catalog?: unknown };
  try {
    payload = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }

  const turns = (payload.messages ?? [])
    .filter((t) => (t.content ?? "").trim().length > 0)
    .slice(-MAX_TURNS)
    .map((t) => ({
      role: t.role === "assistant" ? "model" : "user",
      parts: [{ text: String(t.content).slice(0, MAX_CONTENT) }],
    }));
  if (turns.length === 0) return json({ error: "empty_messages" }, 400);

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 25_000);
  let resp: Response;
  try {
    resp = await fetch(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent",
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-goog-api-key": apiKey,
        },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: buildSystemPrompt(payload.catalog) }] },
          contents: turns,
          generationConfig: { temperature: 0.4, maxOutputTokens: 600 },
        }),
        signal: controller.signal,
      },
    );
  } catch {
    clearTimeout(timeout);
    return json({ error: "ai_unreachable" }, 504);
  }
  clearTimeout(timeout);

  if (!resp.ok) return json({ error: "ai_upstream_error" }, 502);

  let reply = "";
  try {
    const data = await resp.json();
    const parts = data?.candidates?.[0]?.content?.parts ?? [];
    reply = parts
      .map((p: { text?: string }) => p.text ?? "")
      .join("\n")
      .trim();
  } catch {
    return json({ error: "ai_bad_response" }, 502);
  }
  if (!reply) return json({ error: "empty_reply" }, 502);

  return json({ reply });
});
