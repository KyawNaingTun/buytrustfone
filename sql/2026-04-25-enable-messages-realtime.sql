-- Ensure the `messages` table is published via Supabase Realtime so
-- INSERT/UPDATE events reach subscribers (admin dashboard group chat,
-- mobile chat screens). Idempotent — safe to re-run.
--
-- Run in the Supabase SQL editor.

-- 1. Add messages to the realtime publication if missing.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'messages'
  ) then
    execute 'alter publication supabase_realtime add table public.messages';
  end if;
end
$$;

-- 2. Ensure full row data is delivered (not just primary keys), so the
-- payload contains conversation_id, sender_id, content, created_at, etc.
alter table public.messages replica identity full;

-- 3. Sanity check — list realtime publications for `messages`.
select schemaname, tablename
from pg_publication_tables
where pubname = 'supabase_realtime'
  and tablename = 'messages';
