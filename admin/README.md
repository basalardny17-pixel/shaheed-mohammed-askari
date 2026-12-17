# لوحة إدارة موكب الشهيد محمد العسكري

لوحة ويب منفصلة عن الموقع الإلكتروني، وتدير محتوى تطبيق الهاتف عبر مشروع Supabase مستقل.

## التشغيل المحلي

1. أنشئ مشروع Supabase جديداً مخصصاً للتطبيق.
2. نفّذ ملف `../supabase/schema.sql` في SQL Editor.
3. أنشئ مستخدم المدير الأول من Supabase Authentication.
4. امنح حساب المدير دور admin من SQL Editor بعد إنشاء المستخدم:

```sql
insert into public.profiles (id, display_name, role)
select id, 'مدير النظام', 'admin'
from auth.users
where email = 'ADMIN_EMAIL'
on conflict (id) do update set role = 'admin';
```

استبدل `ADMIN_EMAIL` بالبريد الإلكتروني الحقيقي للمدير قبل تنفيذ الاستعلام.

5. انسخ هذا المجلد إلى بيئة التطوير، وأنشئ ملف `.env` اعتماداً على `.env.example`، ثم أضف رابط مشروع Supabase ومفتاح anon/public فقط.
6. شغّل:

```bash
npm install
npm run dev
```

## البناء والنشر

```bash
npm run build
```

ينتج الموقع الثابت داخل `dist/` ويمكن استضافته على خدمة استضافة مستقلة. لا تستخدم مفتاح `service_role` في متغيرات Vite أو المتصفح.

## ملاحظة الإصدار الحالي

هذه نسخة تأسيسية لإدارة الأخبار والمجالس والوسائط والمكتبة. يلزم اختبارها مع مشروع Supabase فعلي، وإكمال تجربة رفع الملفات وعرضها في تطبيق الهاتف قبل اعتبارها جاهزة للإنتاج.
