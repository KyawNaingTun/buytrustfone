-- =====================================================================
-- Credit earning rules — admin-managed catalog of ways users can earn
-- free credits + per-user ledger of awarded earnings.
--
-- Applied via Supabase migrations:
--   credit_earning_rules_and_ledger
--   credit_earning_award_rpc
--   credit_earning_triggers
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Tables
-- ---------------------------------------------------------------------

create table public.credit_earning_rules (
  key         text primary key,
  amount      int  not null check (amount >= 0),
  label       text not null,
  description text,
  is_active   boolean not null default true,
  sort_order  int  not null default 100,
  updated_at  timestamptz default now(),
  updated_by  uuid references public.users(id)
);

create table public.user_credit_earnings (
  user_id    uuid not null references public.users(id) on delete cascade,
  rule_key   text not null references public.credit_earning_rules(key)
                  on update cascade on delete restrict,
  amount     int  not null,
  awarded_at timestamptz default now(),
  primary key (user_id, rule_key)
);

create index user_credit_earnings_user_idx
  on public.user_credit_earnings(user_id, awarded_at desc);

-- ---------------------------------------------------------------------
-- 2. RLS — public read for rules; per-user read for ledger; admin all
-- ---------------------------------------------------------------------

alter table public.credit_earning_rules enable row level security;
create policy "Public read earning rules"
  on public.credit_earning_rules for select using (true);
create policy "Admin manage earning rules"
  on public.credit_earning_rules for all
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text)
  with check (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

alter table public.user_credit_earnings enable row level security;
create policy "Users read own earnings"
  on public.user_credit_earnings for select using (auth.uid() = user_id);
create policy "Admin read all earnings"
  on public.user_credit_earnings for select
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);
-- Writes only via SECURITY DEFINER award_earning() function below.

-- updated_at trigger
create or replace function public.touch_credit_earning_rules_updated_at()
returns trigger language plpgsql security invoker
set search_path = public as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger credit_earning_rules_set_updated_at
  before update on public.credit_earning_rules
  for each row execute function public.touch_credit_earning_rules_updated_at();

-- ---------------------------------------------------------------------
-- 3. award_earning RPC — single source of truth for granting an
-- earning rule. Idempotent via the ledger primary key.
-- Inactive/unknown rules silently no-op so admins can disable a rule
-- without back-pressure on triggers.
-- ---------------------------------------------------------------------

create or replace function public.award_earning(
  p_user_id  uuid,
  p_rule_key text
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_amount int;
  v_label  text;
begin
  select amount, label
    into v_amount, v_label
    from public.credit_earning_rules
   where key = p_rule_key and is_active = true;

  if v_amount is null then
    return;
  end if;

  insert into public.user_credit_earnings (user_id, rule_key, amount)
  values (p_user_id, p_rule_key, v_amount)
  on conflict (user_id, rule_key) do nothing;

  if not found then
    return;
  end if;

  perform public.add_credits(
    p_user_id,
    v_amount,
    'Bonus: ' || v_label,
    'bonus',
    null
  );
end;
$$;

revoke execute on function public.award_earning(uuid, text)
  from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 4. Triggers (Tier 2)
-- ---------------------------------------------------------------------

-- signup_bonus
create or replace function public.award_signup_bonus()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  perform public.award_earning(new.id, 'signup_bonus');
  return new;
end;
$$;

drop trigger if exists users_signup_bonus_award on public.users;
create trigger users_signup_bonus_award
  after insert on public.users
  for each row execute function public.award_signup_bonus();

-- phone_verified
create or replace function public.award_phone_verified()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  if old.verified_at is null and new.verified_at is not null then
    perform public.award_earning(new.id, 'phone_verified');
  end if;
  return new;
end;
$$;

drop trigger if exists users_phone_verified_award on public.users;
create trigger users_phone_verified_award
  after update of verified_at on public.users
  for each row execute function public.award_phone_verified();

-- profile_completed (idempotent, safe to fire on every edit)
create or replace function public.award_profile_completed()
returns trigger language plpgsql security definer
set search_path = public as $$
declare v_complete boolean;
begin
  v_complete :=
    coalesce(length(trim(new.name)),       0) > 0 and
    coalesce(length(trim(new.avatar_url)), 0) > 0 and
    coalesce(length(trim(new.city)),       0) > 0 and
    coalesce(length(trim(new.state)),      0) > 0;
  if v_complete then
    perform public.award_earning(new.id, 'profile_completed');
  end if;
  return new;
end;
$$;

drop trigger if exists users_profile_completed_award on public.users;
create trigger users_profile_completed_award
  after insert or update of name, avatar_url, city, state on public.users
  for each row execute function public.award_profile_completed();

-- first_listing
create or replace function public.award_first_listing()
returns trigger language plpgsql security definer
set search_path = public as $$
declare v_count int;
begin
  if new.seller_id is null then
    return new;
  end if;
  select count(*) into v_count
    from public.devices
   where seller_id = new.seller_id;
  if v_count = 1 then
    perform public.award_earning(new.seller_id, 'first_listing');
  end if;
  return new;
end;
$$;

drop trigger if exists devices_first_listing_award on public.devices;
create trigger devices_first_listing_award
  after insert on public.devices
  for each row execute function public.award_first_listing();

-- Lock down trigger helpers — only the triggers themselves should invoke
-- them, not /rest/v1/rpc clients.
revoke execute on function public.award_signup_bonus()       from public, anon, authenticated;
revoke execute on function public.award_phone_verified()     from public, anon, authenticated;
revoke execute on function public.award_profile_completed()  from public, anon, authenticated;
revoke execute on function public.award_first_listing()      from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 5. Seed rules
-- ---------------------------------------------------------------------

insert into public.credit_earning_rules (key, amount, label, description, sort_order) values
  ('signup_bonus',       100, 'Welcome bonus',
   'Get free credits the moment you create your account.', 1),
  ('phone_verified',      50, 'Verify your phone',
   'Confirm your phone number with an OTP to unlock credits.', 2),
  ('profile_completed',   50, 'Complete your profile',
   'Add your name, photo, and city to earn credits.', 3),
  ('first_listing',       50, 'Post your first listing',
   'Earn credits when your first device goes live.', 4),
  ('referral',           200, 'Refer a friend',
   'Earn credits when a friend you referred completes their first trade.', 5),
  ('daily_login',         10, 'Daily login',
   'Open the app each day to claim a small credit reward.', 6)
on conflict (key) do nothing;
