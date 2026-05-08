-- =====================================================================
-- Credit earnings — Tier 3: referrals + daily login.
--
-- Applied via Supabase migrations:
--   user_credit_earnings_reference
--   user_referral_code_columns
--   referral_award_on_phone_verify
--
-- daily_login claim happens via the api_app endpoint
--   POST /api/credits/award/daily-login
-- which calls award_earning(user_id, 'daily_login', YYYY-MM-DD).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Generalize the ledger so a single rule can fire multiple times
--    with distinct references.
-- ---------------------------------------------------------------------

alter table public.user_credit_earnings
  add column reference_id text not null default '';

alter table public.user_credit_earnings
  drop constraint user_credit_earnings_pkey;

alter table public.user_credit_earnings
  add primary key (user_id, rule_key, reference_id);

create index if not exists user_credit_earnings_user_rule_idx
  on public.user_credit_earnings(user_id, rule_key);

-- ---------------------------------------------------------------------
-- 2. award_earning gains an optional reference_id (default '').
--    Existing one-shot callers continue to work unchanged.
-- ---------------------------------------------------------------------

drop function if exists public.award_earning(uuid, text);

create or replace function public.award_earning(
  p_user_id      uuid,
  p_rule_key     text,
  p_reference_id text default ''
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

  insert into public.user_credit_earnings (user_id, rule_key, reference_id, amount)
  values (p_user_id, p_rule_key, coalesce(p_reference_id, ''), v_amount)
  on conflict (user_id, rule_key, reference_id) do nothing;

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

revoke execute on function public.award_earning(uuid, text, text)
  from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 3. Referral code generator — 6-char unambiguous alphabet
--    (no I, O, 0, 1). Retries on collision.
-- ---------------------------------------------------------------------

create or replace function public.generate_referral_code()
returns text language plpgsql security definer
set search_path = public as $$
declare
  v_chars    constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_code     text;
  v_attempts int := 0;
begin
  loop
    v_code := '';
    for i in 1..6 loop
      v_code := v_code || substr(v_chars, ceil(random() * length(v_chars))::int, 1);
    end loop;
    if not exists (select 1 from public.users where referral_code = v_code) then
      return v_code;
    end if;
    v_attempts := v_attempts + 1;
    if v_attempts > 10 then
      raise exception 'failed to generate unique referral code';
    end if;
  end loop;
end;
$$;

revoke execute on function public.generate_referral_code()
  from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 4. Add referral_code + referred_by columns to users.
-- ---------------------------------------------------------------------

alter table public.users add column referral_code text;
alter table public.users add column referred_by uuid references public.users(id);

alter table public.users
  add constraint users_referred_by_not_self
  check (referred_by is null or referred_by <> id);

update public.users set referral_code = public.generate_referral_code()
 where referral_code is null;

alter table public.users alter column referral_code set not null;
create unique index users_referral_code_unique_idx
  on public.users (referral_code);

-- Auto-issue on every new row.
create or replace function public.assign_referral_code()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  if new.referral_code is null or length(new.referral_code) = 0 then
    new.referral_code := public.generate_referral_code();
  end if;
  return new;
end;
$$;

revoke execute on function public.assign_referral_code()
  from public, anon, authenticated;

drop trigger if exists users_assign_referral_code on public.users;
create trigger users_assign_referral_code
  before insert on public.users
  for each row execute function public.assign_referral_code();

-- ---------------------------------------------------------------------
-- 5. Replace award_phone_verified with a richer version that pays the
-- referrer (if any) when the referee verifies their phone. The ledger
-- guarantees one payout per (referrer, referee) pair.
-- ---------------------------------------------------------------------

create or replace function public.award_phone_verified()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  if old.verified_at is not null or new.verified_at is null then
    return new;
  end if;

  perform public.award_earning(new.id, 'phone_verified');

  if new.referred_by is not null then
    perform public.award_earning(new.referred_by, 'referral', new.id::text);
  end if;

  return new;
end;
$$;

revoke execute on function public.award_phone_verified()
  from public, anon, authenticated;
