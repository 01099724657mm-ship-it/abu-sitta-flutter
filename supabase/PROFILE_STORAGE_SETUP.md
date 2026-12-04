# إعداد تخزين صور العميل على Supabase

التطبيق بيرفع صورة العميل على Supabase Storage في bucket اسمه `avatars`
(مسار: `<user_id>/avatar.jpg`) ويحاول إنشاء الـbucket تلقائيًا أول مرة.
لو مفاتيح anon مش مسموح لها بإنشاء buckets، نفّذ SQL ده مرة واحدة من
**Supabase Dashboard > SQL Editor**:

```sql
-- 1) إنشاء bucket عام للصور (لو مش موجود)
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- 2) سياسات الصلاحيات: كل مستخدم مسجل يقدر يرفع ويحدّث صورته فقط
create policy "avatar insert own"
on storage.objects for insert to authenticated
with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "avatar update own"
on storage.objects for update to authenticated
using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "avatar read all"
on storage.objects for select to public
using (bucket_id = 'avatars');
```

ملاحظات:
- بيانات الملف الشخصي (الاسم، الرقم، العنوان، الإحداثيات) بتتخزن في
  `auth.users.user_metadata` تلقائيًا لما العميل يأكد بياناته.
- الصورة بتتحفظ محليًا كمان، وبتترجع من الخادم بعد إعادة تنزيل التطبيق.
