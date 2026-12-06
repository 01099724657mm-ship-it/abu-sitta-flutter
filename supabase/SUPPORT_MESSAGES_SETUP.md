-- جدول رسائل «تواصل معنا»: العميل يبعت، الأدمن يشوف ويرد، والرد يظهر للعميل في الشات.
-- شغّل السكريبت ده مرة واحدة في Supabase (SQL Editor) ثم اضغط Run.

create table if not exists public.support_messages (
  id uuid primary key default gen_random_uuid(),
  branch_id uuid not null default '11111111-1111-4111-8111-111111111111',
  customer_id uuid not null references auth.users(id) on delete cascade,
  customer_name text not null default '',
  customer_phone text not null default '',
  body text not null default '',
  image_path text,
  reply text,
  replied_by uuid references auth.users(id),
  replied_at timestamptz,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists support_messages_customer_idx
  on public.support_messages (customer_id, created_at desc);
create index if not exists support_messages_branch_idx
  on public.support_messages (branch_id, created_at desc);

alter table public.support_messages enable row level security;

-- العميل: يشوف رسايله بس ويضيف رسالة جديدة
drop policy if exists "customer read own support messages" on public.support_messages;
create policy "customer read own support messages"
  on public.support_messages for select
  using (auth.uid() = customer_id);

drop policy if exists "customer insert own support messages" on public.support_messages;
create policy "customer insert own support messages"
  on public.support_messages for insert
  with check (auth.uid() = customer_id);

-- الموظف (الأدمن): يشوف كل الرسايل ويرد ويعلّم كمقروء
drop policy if exists "staff read support messages" on public.support_messages;
create policy "staff read support messages"
  on public.support_messages for select
  using (
    exists (
      select 1 from public.staff_members s
      where s.user_id = auth.uid()
        and s.is_active = true
        and s.branch_id = support_messages.branch_id
    )
  );

drop policy if exists "staff update support messages" on public.support_messages;
create policy "staff update support messages"
  on public.support_messages for update
  using (
    exists (
      select 1 from public.staff_members s
      where s.user_id = auth.uid()
        and s.is_active = true
        and s.branch_id = support_messages.branch_id
    )
  );
