-- Storage bucket for top-up payment proof screenshots.
--
-- Files are stored at `topup-screenshots/<user_id>/<uuid>.<ext>` so we can
-- authorize writes per-user via the first folder segment.
--
-- Reads are public so the admin dashboard can render the proof via
-- getPublicUrl(...). URLs include a random UUID and are only shared with
-- admins, but treat them as public — no PII other than the screenshot itself.
-- Listing is locked down: SELECT requires the user to own the folder, or to
-- be an admin (matches the dashboard which uses the service role).
--
-- Idempotent — safe to re-run.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'topup-screenshots', 'topup-screenshots', true,
  5 * 1024 * 1024, -- 5 MB
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Users read own topup screenshots" on storage.objects;
create policy "Users read own topup screenshots"
on storage.objects for select
to authenticated
using (
  bucket_id = 'topup-screenshots'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Admins read all topup screenshots" on storage.objects;
create policy "Admins read all topup screenshots"
on storage.objects for select
to authenticated
using (
  bucket_id = 'topup-screenshots'
  and (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text)
);

drop policy if exists "Users upload own topup screenshot" on storage.objects;
create policy "Users upload own topup screenshot"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'topup-screenshots'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users update own topup screenshot" on storage.objects;
create policy "Users update own topup screenshot"
on storage.objects for update
to authenticated
using (
  bucket_id = 'topup-screenshots'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'topup-screenshots'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users delete own topup screenshot" on storage.objects;
create policy "Users delete own topup screenshot"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'topup-screenshots'
  and (storage.foldername(name))[1] = auth.uid()::text
);
