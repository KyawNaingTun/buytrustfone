-- Per-user "saved" / "favourite" device list.
--
-- Composite primary key on (user_id, device_id) gives idempotent saves and a
-- natural unique constraint. Both FKs cascade so deleting a user or a device
-- cleans up its saves automatically.
--
-- RLS: rows are user-scoped (user_id = auth.uid()) for SELECT/INSERT/DELETE.
-- UPDATE is intentionally not granted — saves are toggle-only (insert/delete).
--
-- Realtime is enabled so the heart icon flips live across the user's
-- sessions when they save/unsave from another device.
--
-- Idempotent — safe to re-run.

create table if not exists public.saved_devices (
  user_id uuid not null references public.users(id) on delete cascade,
  device_id uuid not null references public.devices(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, device_id)
);

create index if not exists saved_devices_device_idx
  on public.saved_devices (device_id);

alter table public.saved_devices enable row level security;

drop policy if exists "Users see own saves" on public.saved_devices;
create policy "Users see own saves"
on public.saved_devices for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "Users insert own saves" on public.saved_devices;
create policy "Users insert own saves"
on public.saved_devices for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "Users delete own saves" on public.saved_devices;
create policy "Users delete own saves"
on public.saved_devices for delete
to authenticated
using (user_id = auth.uid());

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'saved_devices'
  ) then
    execute 'alter publication supabase_realtime add table public.saved_devices';
  end if;
end
$$;
alter table public.saved_devices replica identity full;
