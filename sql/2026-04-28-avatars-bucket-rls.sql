-- Storage RLS for the `avatars` bucket. The bucket existed but had no
-- INSERT/UPDATE/DELETE policies, so authenticated avatar uploads were being
-- rejected with "new row violates row-level security policy for table objects".
--
-- Files are stored at `avatars/<user_id>/<timestamp>.jpg` (see
-- mobile_app/lib/features/profile/data/profile_repository.dart), so we
-- authorize based on the first folder segment matching auth.uid().
--
-- Reads are unaffected: the bucket is public, so the app reads via
-- `getPublicUrl(...)` which doesn't go through storage.objects RLS.
--
-- Idempotent — safe to re-run.

-- SELECT must also be granted: supabase-storage does an internal row read
-- after INSERT (and a conflict check when upsert=true) using the caller's
-- JWT. Without a SELECT policy, that internal read fails and the SDK
-- surfaces it as a row-level-security error even though the write would
-- have succeeded. The bucket is public, so this is just metadata read via
-- the REST API.
drop policy if exists "Public read avatars" on storage.objects;
create policy "Public read avatars"
on storage.objects for select
to public
using (bucket_id = 'avatars');

drop policy if exists "Users upload own avatar" on storage.objects;
create policy "Users upload own avatar"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users update own avatar" on storage.objects;
create policy "Users update own avatar"
on storage.objects for update
to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users delete own avatar" on storage.objects;
create policy "Users delete own avatar"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- Sanity check.
select policyname, cmd
from pg_policies
where schemaname = 'storage' and tablename = 'objects'
  and policyname ilike '%avatar%';
