-- Storage buckets for admin-managed branding assets:
--   `brands`      — brand logos
--   `collections` — collection cover images
--
-- Each owns its own RLS so they can drift independently. Reads are public
-- (so the mobile app and admin dashboard can render via getPublicUrl);
-- writes are admin-only via the JWT app_metadata.role claim.
--
-- Idempotent — safe to re-run.
--
-- An earlier iteration of this file used a single `branding` bucket with
-- folder prefixes (`branding/brands/...`, `branding/collections/...`);
-- that bucket may still exist (Storage forbids dropping it from PG
-- directly) but is unused — drop it from the Supabase Storage UI if you
-- like.

-- Strip the old `branding` policies if any are left over.
drop policy if exists "Public read branding" on storage.objects;
drop policy if exists "Admins upload branding" on storage.objects;
drop policy if exists "Admins update branding" on storage.objects;
drop policy if exists "Admins delete branding" on storage.objects;

------------------------------------------------------------------
-- 1. brands bucket
------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'brands', 'brands', true,
  5 * 1024 * 1024, -- 5 MB
  array['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public read brands" on storage.objects;
create policy "Public read brands"
on storage.objects for select
to public
using (bucket_id = 'brands');

drop policy if exists "Admins upload brands" on storage.objects;
create policy "Admins upload brands"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'brands'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
);

drop policy if exists "Admins update brands" on storage.objects;
create policy "Admins update brands"
on storage.objects for update
to authenticated
using (
  bucket_id = 'brands'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
)
with check (
  bucket_id = 'brands'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
);

drop policy if exists "Admins delete brands" on storage.objects;
create policy "Admins delete brands"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'brands'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
);

------------------------------------------------------------------
-- 2. collections bucket
------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'collections', 'collections', true,
  5 * 1024 * 1024,
  array['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public read collections" on storage.objects;
create policy "Public read collections"
on storage.objects for select
to public
using (bucket_id = 'collections');

drop policy if exists "Admins upload collections" on storage.objects;
create policy "Admins upload collections"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'collections'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
);

drop policy if exists "Admins update collections" on storage.objects;
create policy "Admins update collections"
on storage.objects for update
to authenticated
using (
  bucket_id = 'collections'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
)
with check (
  bucket_id = 'collections'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
);

drop policy if exists "Admins delete collections" on storage.objects;
create policy "Admins delete collections"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'collections'
  and ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
);
