-- إخفاء معرّف المحرّر (created_by) وملاحظة الرفض وغيرهما عن الزائر
-- الحالة: طُبِّق على القاعدة يوم 17 دجنبر 2026 بعد نشر تقسيم الأساتذة (commit 3345337).
-- لأن النسخة القديمة تطلب select=* فيتوقف الموقع عند الزوار إن طُبِّق هذا قبلها.
begin;
revoke select on public.resources from anon;
grant select (id, spec, sem, module, type, title, url, year, teacher, status, created_at) on public.resources to anon;
commit;

-- التراجع:
-- grant select on public.resources to anon;
