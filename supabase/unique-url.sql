-- منع تكرار روابط المصادر في دروسي (يوسف وأحمد، 15 دجنبر 2026)
-- الحالة: جاهز، لم يُطبَّق بعد على القاعدة الحية. يُطبَّق بموافقة مبارك.
--
-- الفكرة: رابطان يُعدّان مكررين إذا تطابقا بعد حذف https:// و www. والشرطات المائلة في آخرهما،
-- مع تجاهل حالة الأحرف في اسم الموقع فقط (مسار الرابط يبقى كما هو لأن روابط Drive مثلاً تفرّق بين الأحرف).
-- المصادر المرفوضة (rejected) لا تدخل في المقارنة، حتى يستطيع المحرّر اقتراح الرابط من جديد.
-- الموقع يعرض عند الرفض: «هذا الرابط موجود مسبقاً في المنصة أو ينتظر المراجعة.» (رمز الخطأ 23505)
-- نفس القاعدة مكتوبة في app.js في الدالة urlKey، فإذا غيّرت إحداهما غيّر الأخرى.

begin;

create or replace function public.url_key(u text) returns text
language sql immutable strict parallel safe set search_path = ''
as $$
  select lower(split_part(x, '/', 1)) || substr(x, length(split_part(x, '/', 1)) + 1)
  from (select regexp_replace(regexp_replace(btrim(u), '^https://(www\.)?', '', 'i'), '/+$', '') as x) t
$$;

-- الزائر (anon) لا يضيف مصادر فلا يحتاجها. المسجَّل (authenticated) يحتاجها لأن الفهرس يستدعيها باسمه عند الإضافة والتعديل.
revoke execute on function public.url_key(text) from public, anon;
grant execute on function public.url_key(text) to authenticated;

create unique index if not exists resources_url_key_uniq
  on public.resources (public.url_key(url))
  where status <> 'rejected';

commit;

-- التراجع:
-- drop index if exists public.resources_url_key_uniq;
-- drop function if exists public.url_key(text);
