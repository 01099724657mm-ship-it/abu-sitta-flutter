-- FCM push wiring: tokens -> edge function -> Firebase.
-- Idempotent; safe to re-run.
create extension if not exists pg_net;

create table if not exists public.app_secrets (
  name text primary key,
  value text not null
);
alter table public.app_secrets enable row level security;

-- Must match the PUSH_SECRET GitHub/edge-function secret.
insert into public.app_secrets(name, value)
  values ('push_secret', '4009c16ba7c0a19bd5dabf97d701b662a4c75fad04bf1a1b')
  on conflict (name) do update set value = excluded.value;

-- Generic sender: posts to the push-send edge function.
create or replace function public.push_to_users(
  p_user_ids uuid[], p_title text, p_body text, p_data jsonb default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_secret text;
begin
  if p_user_ids is null or array_length(p_user_ids, 1) is null then return; end if;
  select value into v_secret from app_secrets where name = 'push_secret';
  if v_secret is null then return; end if;
  perform net.http_post(
    url := 'https://onrdqknebxzjteudekti.supabase.co/functions/v1/push-send',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-push-secret', v_secret),
    body := jsonb_build_object(
      'user_ids', to_jsonb(p_user_ids),
      'title', coalesce(p_title, 'أبو سته'),
      'body', coalesce(p_body, ''),
      'data', coalesce(p_data, '{}'::jsonb))
  );
end $$;

-- 1) Any customer_notifications row (order updates, price approvals, ...)
--    becomes a push to that customer.
create or replace function public.on_customer_notification()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.push_to_users(
    array[new.customer_id],
    new.title,
    new.body,
    jsonb_build_object('type', 'order', 'order_id', coalesce(new.order_id::text, '')));
  return null;
end $$;
drop trigger if exists trg_customer_notification_push on public.customer_notifications;
create trigger trg_customer_notification_push
  after insert on public.customer_notifications
  for each row execute function public.on_customer_notification();

-- 2) New order -> push every active store manager.
create or replace function public.on_new_order_admins()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ids uuid[];
begin
  select coalesce(array_agg(distinct sm.user_id), '{}') into v_ids
    from staff_members sm
    where sm.is_active and sm.role in ('owner', 'branch_manager');
  perform public.push_to_users(v_ids, 'طلب جديد',
    'في طلب جديد في التطبيق — افتحه لتأكيده.',
    jsonb_build_object('type', 'new_order', 'order_id', new.id::text));
  return null;
end $$;
drop trigger if exists trg_new_order_admins on public.orders;
create trigger trg_new_order_admins
  after insert on public.orders
  for each row execute function public.on_new_order_admins();

-- 3) Order becomes ready -> push every active delivery driver.
create or replace function public.on_order_ready_drivers()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ids uuid[];
begin
  if new.status is not distinct from old.status or new.status <> 'ready' then
    return null;
  end if;
  select coalesce(array_agg(distinct sm.user_id), '{}') into v_ids
    from staff_members sm
    where sm.is_active and sm.role = 'delivery';
  perform public.push_to_users(v_ids, 'في طلب جاهز للتوصيل',
    'طلب اتحط جاهز — افتح التطبيق واقبله.',
    jsonb_build_object('type', 'ready', 'order_id', new.id::text));
  return null;
end $$;
drop trigger if exists trg_order_ready_drivers on public.orders;
create trigger trg_order_ready_drivers
  after update of status on public.orders
  for each row execute function public.on_order_ready_drivers();

-- 4) New driver application -> push store managers.
create or replace function public.on_driver_application()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ids uuid[];
begin
  select coalesce(array_agg(distinct sm.user_id), '{}') into v_ids
    from staff_members sm
    where sm.is_active and sm.role in ('owner', 'branch_manager');
  perform public.push_to_users(v_ids, 'طلب انضمام مندوب جديد',
    'في حد عايز يشتغل مندوب — راجع طلبه من قسم المندوبين.',
    jsonb_build_object('type', 'driver_application'));
  return null;
end $$;
drop trigger if exists trg_driver_application_push on public.driver_applications;
create trigger trg_driver_application_push
  after insert on public.driver_applications
  for each row execute function public.on_driver_application();

-- 5) Customer support message -> push store managers.
create or replace function public.on_customer_chat()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ids uuid[];
begin
  if new.sender <> 'customer' then return null; end if;
  select coalesce(array_agg(distinct sm.user_id), '{}') into v_ids
    from staff_members sm
    where sm.is_active and sm.role in ('owner', 'branch_manager');
  perform public.push_to_users(v_ids, 'رسالة جديدة من عميل',
    'في رسالة جديدة في تبويب الرسائل — افتح التطبيق للرد.',
    jsonb_build_object('type', 'chat'));
  return null;
end $$;
drop trigger if exists trg_customer_chat_push on public.chat_messages;
create trigger trg_customer_chat_push
  after insert on public.chat_messages
  for each row execute function public.on_customer_chat();
