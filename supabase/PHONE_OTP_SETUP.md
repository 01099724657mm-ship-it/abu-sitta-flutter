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

1. For WhatsApp-only delivery, create a Meta WhatsApp Cloud API app and
   configure a WhatsApp **Authentication** template with a Copy Code button
   and a five-minute expiry. Its OTP placeholder must be variable `1`
   (`{{1}}`). WhatsApp requires an approved authentication template for these
   outbound OTP messages. SMS delivery is optional and needs a separate
   provider such as a production Twilio SMS sender.
2. Add the secrets for the channel(s) you configure to the Supabase project
   (never to Flutter or Git):

   Preferred WhatsApp-only setup (no Twilio required):

   - `META_PHONE_NUMBER_ID`
   - `META_WHATSAPP_TOKEN`
   - `META_WHATSAPP_TEMPLATE_NAME`: an approved WhatsApp Authentication
     template whose body contains one text variable for the six-digit OTP.
   - `META_WHATSAPP_TEMPLATE_LANGUAGE`: template locale, for example `ar`.

   - `SEND_SMS_HOOK_SECRET`: a fresh Standard Webhooks secret in Supabase's
     `v1,whsec_...` format. Use the same value for the Auth Hook and Edge
     Function.
   Optional Twilio delivery:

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
4. Configure Supabase Authentication: enable Phone sign-in; set OTP length to
   6, expiry to 300 seconds, and minimum resend interval to 60 seconds; then
   point **Send SMS** to the deployed function URL and use the same hook secret.
   The project's Auth dashboard must be configured and saved; `config.toml`
   documents the desired settings but does not update a hosted project by
   itself.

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

- Confirm each configured channel delivers the same six-digit code to the
  intended real E.164 number; WhatsApp-only setups do not require Twilio.
- Confirm the code is rejected after five minutes and cannot be reused.
- Confirm resend is blocked for 60 seconds, invalid codes are rejected, and
  Supabase's Auth rate limits reject repeated sends/verifications.
- Test one channel failing independently and then both channels failing.
