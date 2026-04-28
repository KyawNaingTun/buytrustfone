-- Ensure `safe_trading_requests` and `conversations` flow through Supabase
-- Realtime so the chat UI reacts live to:
--   * a buyer creating a new request (banner hides, status timeline shows)
--   * an admin accepting/rejecting/verifying/completing the request
--   * `conversations.is_group_chat` flipping to true when an admin joins
--
-- Without this, the Flutter `.stream()` calls on these tables only get the
-- initial SELECT and never see INSERT/UPDATE events, so the banner can stay
-- visible even after the buyer just created a request — which is what was
-- causing duplicates.
--
-- Idempotent — safe to re-run. Run in the Supabase SQL editor.

-- 1. Add safe_trading_requests to the realtime publication if missing.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'safe_trading_requests'
  ) then
    execute 'alter publication supabase_realtime add table public.safe_trading_requests';
  end if;
end
$$;

-- 2. Add conversations to the realtime publication if missing (so the chat
--    screen sees `is_group_chat` flip the moment an admin accepts).
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'conversations'
  ) then
    execute 'alter publication supabase_realtime add table public.conversations';
  end if;
end
$$;

-- 3. Deliver full row data (not just primary keys) so the payload carries
--    conversation_id, status, admin_id, *_verified_at, is_group_chat, etc.
alter table public.safe_trading_requests replica identity full;
alter table public.conversations         replica identity full;

-- 4. Sanity check.
select schemaname, tablename
from pg_publication_tables
where pubname = 'supabase_realtime'
  and tablename in ('safe_trading_requests', 'conversations');
