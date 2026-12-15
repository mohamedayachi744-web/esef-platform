-- قواعد RLS والدوال في قاعدة دروسي كما هي في 15 دجنبر 2026 (بعد إصلاح يوسف وأحمد)
-- للحفظ في المستودع كمرجع: supabase/policies.sql

-- الدوال
CREATE OR REPLACE FUNCTION public.is_admin() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO '' AS $$
  select exists (select 1 from public.admins where user_id = (select auth.uid()));
$$;
CREATE OR REPLACE FUNCTION public.is_editor() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO '' AS $$
  select exists (select 1 from public.editors where user_id = (select auth.uid()));
$$;
-- log_resource_change() وlimit_reports(): انظر supabase-audit.md وsupabase-fixes.sql

-- RLS مفعّل على: admins, editors, audit_log, reports, resources

-- السياسات
create policy "admins read self" on public.admins as PERMISSIVE for SELECT to authenticated using ((user_id = ( SELECT auth.uid() AS uid)));
create policy "admin read audit" on public.audit_log as PERMISSIVE for SELECT to authenticated using (is_admin());
create policy "editors read self" on public.editors as PERMISSIVE for SELECT to authenticated using ((user_id = ( SELECT auth.uid() AS uid)));
create policy "admin delete reports" on public.reports as PERMISSIVE for DELETE to authenticated using (is_admin());
create policy "admin read reports" on public.reports as PERMISSIVE for SELECT to authenticated using (is_admin());
create policy "admin update reports" on public.reports as PERMISSIVE for UPDATE to authenticated using (is_admin()) with check (is_admin());
create policy "anyone can report" on public.reports as PERMISSIVE for INSERT to anon, authenticated with check ((status = 'open'::text));
create policy "admin update" on public.resources as PERMISSIVE for UPDATE to authenticated using (is_admin()) with check (is_admin());
create policy "delete admin or own unpublished" on public.resources as PERMISSIVE for DELETE to authenticated using ((is_admin() OR (is_editor() AND (created_by = ( SELECT auth.uid() AS uid)) AND (status = ANY (ARRAY['pending'::text, 'rejected'::text])))));
create policy "editor update own unpublished" on public.resources as PERMISSIVE for UPDATE to authenticated using ((is_editor() AND (created_by = ( SELECT auth.uid() AS uid)) AND (status = ANY (ARRAY['pending'::text, 'rejected'::text])))) with check ((is_editor() AND (created_by = ( SELECT auth.uid() AS uid)) AND (status = 'pending'::text) AND (review_note IS NULL)));
create policy "insert admin or pending editor" on public.resources as PERMISSIVE for INSERT to authenticated with check ((is_admin() OR (is_editor() AND (status = 'pending'::text) AND (created_by = ( SELECT auth.uid() AS uid)))));
create policy "read published, own, or admin" on public.resources as PERMISSIVE for SELECT to anon, authenticated using (((status = 'published'::text) OR is_admin() OR (created_by = ( SELECT auth.uid() AS uid))));
