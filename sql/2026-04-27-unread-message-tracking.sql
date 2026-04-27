-- Adds per-user unread tracking for chat conversations.
--
-- 1. `conversation_participants.last_read_at` — timestamp of when the user
--    last read messages in that conversation. Null = never read.
-- 2. `get_user_conversations(p_user_id uuid)` RPC — returns the user's
--    conversations with computed `unread_count` and metadata needed for the
--    chat list (last message, device, other-user info).
-- 3. Adds `conversation_participants` to the supabase_realtime publication so
--    clients can subscribe to read-state changes (multi-device sync).
--
-- Idempotent — safe to re-run.

alter table public.conversation_participants
  add column if not exists last_read_at timestamptz;

create or replace function public.get_user_conversations(p_user_id uuid)
returns table (
  id uuid,
  device_id uuid,
  buyer_id uuid,
  seller_id uuid,
  created_at timestamptz,
  is_group_chat boolean,
  last_message text,
  last_message_at timestamptz,
  unread_count int,
  last_read_at timestamptz,
  device_title text,
  device_image_url text,
  other_user_id uuid,
  other_user_name text,
  other_user_avatar_url text
)
language sql
stable
security definer
set search_path = public
as $$
  with my_convos as (
    select c.id, c.device_id, c.buyer_id, c.seller_id, c.created_at,
           coalesce(c.is_group_chat, false) as is_group_chat,
           cp.last_read_at
    from public.conversations c
    join public.conversation_participants cp
      on cp.conversation_id = c.id and cp.user_id = p_user_id
  ),
  last_msgs as (
    select distinct on (m.conversation_id)
      m.conversation_id, m.content, m.created_at
    from public.messages m
    where m.conversation_id in (select id from my_convos)
    order by m.conversation_id, m.created_at desc
  ),
  unread as (
    select m.conversation_id, count(*)::int as unread_count
    from public.messages m
    join my_convos mc on mc.id = m.conversation_id
    where m.sender_id <> p_user_id
      and (mc.last_read_at is null or m.created_at > mc.last_read_at)
    group by m.conversation_id
  ),
  device_imgs as (
    select distinct on (di.device_id) di.device_id, di.url
    from public.device_images di
    order by di.device_id, di.is_primary desc, di.sort_order asc
  )
  select
    mc.id,
    mc.device_id,
    mc.buyer_id,
    mc.seller_id,
    mc.created_at,
    mc.is_group_chat,
    lm.content as last_message,
    lm.created_at as last_message_at,
    coalesce(u.unread_count, 0) as unread_count,
    mc.last_read_at,
    d.title as device_title,
    di.url as device_image_url,
    case when p_user_id = mc.buyer_id then mc.seller_id else mc.buyer_id end as other_user_id,
    usr.name as other_user_name,
    usr.avatar_url as other_user_avatar_url
  from my_convos mc
  left join last_msgs lm on lm.conversation_id = mc.id
  left join unread u on u.conversation_id = mc.id
  left join public.devices d on d.id = mc.device_id
  left join device_imgs di on di.device_id = mc.device_id
  left join public.users usr
    on usr.id = case when p_user_id = mc.buyer_id then mc.seller_id else mc.buyer_id end
  order by coalesce(lm.created_at, mc.created_at) desc;
$$;

grant execute on function public.get_user_conversations(uuid) to anon, authenticated, service_role;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'conversation_participants'
  ) then
    execute 'alter publication supabase_realtime add table public.conversation_participants';
  end if;
end
$$;

alter table public.conversation_participants replica identity full;
