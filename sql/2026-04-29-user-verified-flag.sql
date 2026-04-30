-- Add a verified flag to public.users so admins can mark trusted sellers.
--
-- Columns:
--   is_verified boolean not null default false
--   verified_at timestamptz null
--
-- The existing "Users update own profile" RLS policy lets a user update any
-- column on their own row. Without protection that would let users
-- self-verify. A BEFORE UPDATE trigger reverts any change to the verified
-- columns unless the caller is the service_role key (backend / SQL editor)
-- or carries the admin claim in their JWT (`app_metadata.role = 'admin'`).
--
-- Idempotent — safe to re-run.

alter table public.users
  add column if not exists is_verified boolean not null default false,
  add column if not exists verified_at timestamptz;

create index if not exists users_is_verified_idx
  on public.users (is_verified) where is_verified;

create or replace function public.guard_users_verified_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  is_admin boolean;
begin
  -- Bypass for privileged Postgres roles. PostgREST sets `LOCAL role` to
  -- `service_role` for service-role requests; the SQL editor / direct
  -- postgres / supabase_admin connections sit on the underlying superuser
  -- where `current_setting('role')` is `'none'`, so we also check
  -- current_user.
  if current_user in ('postgres', 'supabase_admin', 'service_role')
     or current_setting('role', true) in ('service_role', 'supabase_admin') then
    return new;
  end if;

  -- And bypass for users carrying the admin claim in their JWT.
  begin
    is_admin := coalesce(
      (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin',
      false
    );
  exception when others then
    is_admin := false;
  end;
  if is_admin then
    return new;
  end if;

  -- Non-admin caller: revert any change to verified columns.
  if new.is_verified is distinct from old.is_verified then
    new.is_verified := old.is_verified;
  end if;
  if new.verified_at is distinct from old.verified_at then
    new.verified_at := old.verified_at;
  end if;
  return new;
end
$$;

drop trigger if exists guard_users_verified_columns on public.users;
create trigger guard_users_verified_columns
  before update on public.users
  for each row execute function public.guard_users_verified_columns();
