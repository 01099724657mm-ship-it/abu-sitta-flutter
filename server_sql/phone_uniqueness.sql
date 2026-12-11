-- Phone number uniqueness for Abu Sitta customers.
-- One account holds exactly one contact phone, and the same phone cannot
-- be registered on a second account.
--
-- Run in the Supabase dashboard (SQL editor), then deploy the app build
-- that calls contact_phone_available() before saving a phone.

-- 1. Keep profiles.phone in sync with the contact phone the app saves in
--    auth user metadata (raw_user_meta_data->>'contact_phone'), without
--    ever wiping a phone that is already registered.
create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles(id, full_name, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    coalesce(new.phone, nullif(trim(new.raw_user_meta_data->>'contact_phone'), ''))
  )
  on conflict (id) do update
    set phone = coalesce(
          nullif(trim(new.raw_user_meta_data->>'contact_phone'), ''),
          public.profiles.phone
        ),
        updated_at = now();
  return new;
end;
$$;

-- 2. Block, with a clear signal, any write that would put one phone
--    number on two different profiles (covers direct table writes too).
create or replace function public.profiles_guard_phone()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.phone is null or trim(new.phone) = '' then
    return new;
  end if;
  if exists (
    select 1 from public.profiles
    where trim(phone) = trim(new.phone) and id <> new.id
  ) then
    raise exception 'phone_already_in_use';
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_guard_phone_trigger on public.profiles;
create trigger profiles_guard_phone_trigger
  before insert or update of phone on public.profiles
  for each row execute function public.profiles_guard_phone();

-- 3. Hard backstop at the database level.
create unique index if not exists profiles_phone_unique
  on public.profiles (trim(phone))
  where phone is not null and trim(phone) <> '';

-- 4. Callable by the app: is this phone free for the signed-in customer?
create or replace function public.contact_phone_available(p_phone text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select not exists (
    select 1 from public.profiles
    where trim(phone) = trim(p_phone)
      and id <> auth.uid()
  );
$$;

revoke all on function public.contact_phone_available(text) from public, anon;
grant execute on function public.contact_phone_available(text) to authenticated;
