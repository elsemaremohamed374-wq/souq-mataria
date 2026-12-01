# سوق ماتاريا

مشروع متجر إلكتروني عربي (RTL) مبني بواجهة HTML/CSS/JavaScript وSupabase.

## محتويات المشروع
- `index.html`: الصفحة الرئيسية وعرض المتاجر والمنتجات.
- `auth.html`: إنشاء حساب/تسجيل دخول مع اختيار زبون أو تاجر.
- `store.html`: عرض متجر ومنتجاته.
- `dashboard.html`: لوحة التاجر وإدارة بيانات المتجر والمنتجات والطلبات والإعلانات.
- `admin.html`: لوحة الإدارة.
- `assets/config.js`: إعدادات Supabase.
- `assets/app.js`: وظائف مشتركة.
- `assets/style.css`: التصميم.
- `supabase/schema.sql`: الجداول والفهارس وسياسات RLS.

## التشغيل
1. أنشئ مشروعًا جديدًا في Supabase.
2. افتح SQL Editor وشغّل كامل محتوى `supabase/schema.sql`.
3. من Supabase > Project Settings > API انسخ Project URL وPublishable key.
4. ضع القيم في `assets/config.js`.
5. ارفع المجلد كاملًا إلى مستودع GitHub، وفَعّل GitHub Pages من فرع `main` ومجلد الجذر.
6. في Supabase Authentication > URL Configuration أضف رابط GitHub Pages إلى Site URL وRedirect URLs.

## إنشاء أول مدير
1. أنشئ حسابًا عاديًا من `auth.html`.
2. في SQL Editor نفّذ الاستعلام التالي بعد استبدال البريد:
   `update public.profiles set role = 'admin' where email = 'YOUR_EMAIL';`
3. سجّل الخروج ثم الدخول مجددًا.

## ملاحظات تشغيل مهمة
- لا تضع `service_role` key في ملفات الموقع. استخدم Publishable/anon key فقط.
- رفع الصور يحتاج إنشاء Storage bucket باسم `store-media` وجعل القراءة العامة متاحة، مع سياسات رفع تمنع المستخدم من الكتابة إلا داخل مجلد UID الخاص به. لا تضع مفاتيح سرية في JavaScript.
- الدفع الإلكتروني الحقيقي يحتاج حسابًا تجاريًا ومفاتيح مزود دفع مناسبًا لمصر، ويجب تنفيذه من خادم آمن/Edge Function. هذه النسخة تسجل طلبات الإعلانات كـ pending ولا تدّعي تحصيل أموال.
- الشحن، رسائل SMS/WhatsApp، بوابة الدفع، وسياسات الإرجاع تحتاج بيانات مزودين واتفاقات فعلية قبل تفعيلها.
- اختبر السياسات على حساب زبون وحساب تاجر وحساب مدير قبل فتح الموقع للعامة.
