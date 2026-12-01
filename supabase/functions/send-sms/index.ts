import { Webhook } from "https://esm.sh/standardwebhooks@1.0.0";

type AuthHookPayload = {
  user?: { phone?: string };
  sms?: { otp?: string };
};

type Delivery = { channel: "sms" | "whatsapp"; ok: boolean; status?: number };

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

function requiredEnv(name: string): string {
  const value = Deno.env.get(name)?.trim();
  if (!value) throw new Error(`Missing server secret: ${name}`);
  return value;
}

function toE164(phone: string): string {
  if (!/^\+[1-9]\d{7,14}$/.test(phone)) {
    throw new Error("Auth supplied an invalid E.164 phone number");
  }
  return phone;
}

async function sendTwilioMessage(
  fields: Record<string, string>,
): Promise<number> {
  const accountSid = requiredEnv("TWILIO_ACCOUNT_SID");
  const authToken = requiredEnv("TWILIO_AUTH_TOKEN");
  const credentials = btoa(`${accountSid}:${authToken}`);
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 3_800);
  try {
    const response = await fetch(
      `https://api.twilio.com/2010-04-01/Accounts/${accountSid}/Messages.json`,
      {
        method: "POST",
        headers: {
          authorization: `Basic ${credentials}`,
          "content-type": "application/x-www-form-urlencoded",
        },
        body: new URLSearchParams(fields),
        signal: controller.signal,
      },
    );
    // Never log or return Twilio's body: it can contain recipient details.
    return response.status;
  } finally {
    clearTimeout(timeout);
  }
}

async function deliverSms(phone: string, otp: string): Promise<Delivery> {
  try {
    const status = await sendTwilioMessage({
      To: phone,
      From: requiredEnv("TWILIO_SMS_FROM"),
      Body: `رمز أبو سته هو ${otp}. صالح لمدة 5 دقائق، ولا تشاركه مع أي شخص.`,
    });
    return { channel: "sms", ok: status >= 200 && status < 300, status };
  } catch {
    return { channel: "sms", ok: false };
  }
}

async function deliverWhatsApp(phone: string, otp: string): Promise<Delivery> {
  try {
    const phoneNumberId = Deno.env.get("META_PHONE_NUMBER_ID")?.trim();
    const accessToken = Deno.env.get("META_WHATSAPP_TOKEN")?.trim();
    const templateName =
      Deno.env.get("META_WHATSAPP_TEMPLATE_NAME")?.trim() ||
      "abu_sitta_phone_verification";
    const templateLanguage =
      Deno.env.get("META_WHATSAPP_TEMPLATE_LANGUAGE")?.trim() || "ar";

    if (!phoneNumberId || !accessToken) {
      // Keep Twilio WhatsApp as a supported fallback for existing deployments.
      const sender = Deno.env.get("TWILIO_WHATSAPP_FROM")?.trim();
      const contentSid = Deno.env.get("TWILIO_WHATSAPP_CONTENT_SID")?.trim();
      if (!sender || !contentSid) return { channel: "whatsapp", ok: false };
      const status = await sendTwilioMessage({
        To: `whatsapp:${phone}`,
        From: `whatsapp:${sender.replace(/^whatsapp:/, "")}`,
        ContentSid: contentSid,
        ContentVariables: JSON.stringify({ "1": otp }),
      });
      return { channel: "whatsapp", ok: status >= 200 && status < 300, status };
    }

    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 3_800);
    try {
      const response = await fetch(
        `https://graph.facebook.com/v22.0/${phoneNumberId}/messages`,
        {
          method: "POST",
          headers: {
            authorization: `Bearer ${accessToken}`,
            "content-type": "application/json",
          },
          body: JSON.stringify({
            messaging_product: "whatsapp",
            to: phone.replace(/^\+/, ""),
            type: "template",
            template: {
              name: templateName,
              language: { code: templateLanguage },
              components: [
                {
                  type: "body",
                  parameters: [{ type: "text", text: otp }],
                },
              ],
            },
          }),
          signal: controller.signal,
        },
      );
      return {
        channel: "whatsapp",
        ok: response.status >= 200 && response.status < 300,
        status: response.status,
      };
    } finally {
      clearTimeout(timeout);
    }
  } catch {
    return { channel: "whatsapp", ok: false };
  }
}

Deno.serve(async (request) => {
  if (request.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const hookSecret = Deno.env.get("SEND_SMS_HOOK_SECRET")?.trim();
  if (!hookSecret) return json({ error: "hook_not_configured" }, 500);

  const payloadText = await request.text();
  if (payloadText.length > 20_000) return json({ error: "payload_too_large" }, 413);

  let event: AuthHookPayload;
  try {
    // Supabase signs Auth Hook requests with Standard Webhooks headers.
    const verifier = new Webhook(hookSecret.replace(/^v1,whsec_/, ""));
    event = verifier.verify(payloadText, Object.fromEntries(request.headers)) as AuthHookPayload;
  } catch {
    return json({ error: "invalid_hook_signature" }, 401);
  }

  try {
    const phone = toE164(event.user?.phone ?? "");
    const otp = event.sms?.otp ?? "";
    if (!/^\d{6}$/.test(otp)) return json({ error: "invalid_otp_payload" }, 400);

    // Both channels receive the exact OTP generated and managed by Supabase.
    // Each is attempted independently; a working channel remains usable if
    // the other provider/channel rejects delivery.
    const deliveries = await Promise.all([
      deliverSms(phone, otp),
      deliverWhatsApp(phone, otp),
    ]);
    console.info(JSON.stringify({
      event: "otp_delivery",
      sms_ok: deliveries[0].ok,
      whatsapp_ok: deliveries[1].ok,
      sms_status: deliveries[0].status ?? null,
      whatsapp_status: deliveries[1].status ?? null,
    }));

    if (!deliveries.some((delivery) => delivery.ok)) {
      return json({ error: "otp_delivery_failed" }, 502);
    }
    return json({});
  } catch {
    // Avoid logging phone numbers, OTPs, or provider response bodies.
    console.error("OTP hook is missing valid delivery configuration");
    return json({ error: "otp_delivery_not_configured" }, 500);
  }
});
