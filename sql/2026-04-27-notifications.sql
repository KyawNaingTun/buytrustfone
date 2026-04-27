-- Unified notifications system.
--
-- 1. `notifications` — single table for both event and news notifications.
--    * Event rows: `type='event'`, `key` set, `params` holds template variables.
--    * News rows:  `type='news'`,  `key` null, `params` holds title/body/action.
-- 2. `news_notifications` — admin-authored broadcast definitions. One per-user
--    row is fanned out into `notifications` when an admin clicks "Send".
--
-- Idempotent — safe to re-run.

-- ─── notifications (unified table) ────────────────────────────────────────
create table if not exists public.notifications (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.users(id) on delete cascade,
  type       text not null default 'event',
  key        text,
  params     jsonb not null default '{}'::jsonb,
  is_read    boolean not null default false,
  created_at timestamptz not null default now(),
  constraint notifications_type_check check (type in ('event', 'news')),
  constraint notifications_event_key_check check (
    (type = 'event' and key is not null) or
    (type = 'news'  and key is null)
  )
);

create index if not exists notifications_user_id_idx
  on public.notifications(user_id, created_at desc);

create index if not exists notifications_unread_idx
  on public.notifications(user_id, is_read)
  where is_read = false;

alter table public.notifications enable row level security;

drop policy if exists "Users read own notifications" on public.notifications;
create policy "Users read own notifications"
  on public.notifications for select
  using (auth.uid() = user_id);

drop policy if exists "Users update own notifications" on public.notifications;
create policy "Users update own notifications"
  on public.notifications for update
  using (auth.uid() = user_id);

-- Realtime — clients subscribe to their own notifications row stream.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'notifications'
  ) then
    execute 'alter publication supabase_realtime add table public.notifications';
  end if;
end
$$;

alter table public.notifications replica identity full;

-- ─── news_notifications (admin-authored broadcast definitions) ────────────
create table if not exists public.news_notifications (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  body        text not null,
  action_type text not null default 'none',
  action_url  text,
  target      text not null default 'all',
  status      text not null default 'draft',
  sent_at     timestamptz,
  created_by  uuid references public.users(id),
  created_at  timestamptz not null default now(),
  constraint news_notifications_action_type_check
    check (action_type in ('none', 'external_url', 'deep_link')),
  constraint news_notifications_target_check
    check (target in ('all', 'buyers', 'sellers')),
  constraint news_notifications_status_check
    check (status in ('draft', 'sent')),
  constraint news_notifications_action_url_check
    check (action_type = 'none' or (action_url is not null and length(action_url) > 0))
);

create index if not exists news_notifications_status_idx
  on public.news_notifications(status, created_at desc);

alter table public.news_notifications enable row level security;

drop policy if exists "Public read sent news" on public.news_notifications;
create policy "Public read sent news"
  on public.news_notifications for select
  using (status = 'sent');

drop policy if exists "Admin manage news" on public.news_notifications;
create policy "Admin manage news"
  on public.news_notifications for all
  using (auth.jwt() ->> 'role' = 'admin')
  with check (auth.jwt() ->> 'role' = 'admin');

-- ─── unread_notification_count helper ─────────────────────────────────────
create or replace function public.get_unread_notification_count(p_user_id uuid)
returns int
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(count(*), 0)::int
  from public.notifications
  where user_id = p_user_id and is_read = false;
$$;

grant execute on function public.get_unread_notification_count(uuid)
  to anon, authenticated, service_role;
