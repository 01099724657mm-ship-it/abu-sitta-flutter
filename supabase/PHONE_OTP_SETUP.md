# SMS + WhatsApp phone OTP

The app uses Supabase Auth's generated OTP and verification endpoint. The
`send-sms` Auth Hook receives that signed OTP and submits the same code to both
SMS and WhatsApp. Supabase remains responsible for matching the phone number,
expiry, one-time use, signup confirmation, and issuing the authenticated
session.

## Provider setup required once

Preferred no-Twilio production path: use Meta WhatsApp Cloud API. It provides
a Meta test phone number and is the lowest-cost way to start WhatsApp OTP
delivery. Meta may charge delivered authentication messages, and your phone
number/template must pass WhatsApp approval before unrestricted production use.
There is no legitimate free production SMS route for Egypt.

1. In Twilio, enable a production SMS sender and a WhatsApp sender for the
   business. Create and obtain approval for a WhatsApp **Authentication**
   content template with a Copy Code button and a five-minute expiry. Its OTP
   placeholder must be variable `1` (`{{1}}`). WhatsApp requires an approved
   authentication template for these outbound OTP messages.
2. Add these secrets to the Supabase project (never to Flutter or Git):

   Preferred WhatsApp-only setup (no Twilio required):

   - `META_PHONE_NUMBER_ID`
   - `META_WHATSAPP_TOKEN`
   - `META_WHATSAPP_TEMPLATE_NAME`: an approved WhatsApp Authentication
     template whose body contains one text variable for the six-digit OTP.
   - `META_WHATSAPP_TEMPLATE_LANGUAGE`: template locale, for example `ar`.

   - `SEND_SMS_HOOK_SECRET`: a fresh Standard Webhooks secret in Supabase's
     `v1,whsec_...` format. Use the same value for the Auth Hook and Edge
     Function.
   - `TWILIO_ACCOUNT_SID`
   - `TWILIO_AUTH_TOKEN`
   - `TWILIO_SMS_FROM`: the SMS-enabled sender in E.164 format.
   - `TWILIO_WHATSAPP_FROM`: the approved WhatsApp sender in E.164 format.
   - `TWILIO_WHATSAPP_CONTENT_SID`: the approved `whatsapp/authentication`
     Content SID.

3. Link the Supabase CLI to project `onrdqknebxzjteudekti`, set the function
   secrets, then deploy the `send-sms` Edge Function with JWT verification
   disabled. Auth Hook requests are verified using the Standard Webhooks
   signature instead.
4. Push the Auth settings from `config.toml`, then check Supabase Authentication
   settings: Phone sign-in must be enabled; OTP length must be 6, expiry 300
   seconds, minimum resend interval 60 seconds, and **Send SMS** must point to
   the deployed function URL with the same hook secret.

   With Supabase CLI authenticated, deployment is:

   ```sh
   supabase link --project-ref onrdqknebxzjteudekti
   supabase secrets set --env-file /secure/path/phone-otp.env
   supabase functions deploy send-sms --no-verify-jwt
   supabase config push
   ```

   Supabase's Auth dashboard access token and the Twilio credentials must stay
   private. Do not put them in app source, GitHub build secrets, or this chat.

`config.toml` records the required Auth Hook and OTP policy for Supabase CLI
configuration. A hosted project's secrets and provider identities still must
be installed in that project's Supabase/Twilio consoles. Do not use fixed test
OTPs in production.

The hook calls SMS and WhatsApp independently and in parallel. If one channel
fails while the other accepts the send, the user can verify using the message
that arrived; if both fail, Auth returns an error and the app does not advance
to the code screen. Delivery results are logged without phone numbers or OTPs.

## Verification before release

- Confirm the Twilio SMS message and WhatsApp authentication template both
  arrive on the same real E.164 number and carry the same six-digit code.
- Confirm the code is rejected after five minutes and cannot be reused.
- Confirm resend is blocked for 60 seconds, invalid codes are rejected, and
  Supabase's Auth rate limits reject repeated sends/verifications.
- Test one channel failing independently and then both channels failing.
