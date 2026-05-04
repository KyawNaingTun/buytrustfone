-- =====================================================================
-- Credit Point System (Trustfone)
-- Applied via Supabase migrations:
--   credit_point_system_tables
--   credit_point_system_rls
--   credit_point_system_rpc_functions
--   credit_packages_seed_data
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Tables
-- ---------------------------------------------------------------------

create table public.credit_packages (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  name_my     text not null,
  credits     int  not null,
  bonus       int  not null default 0,
  price_mmk   int  not null,
  is_active   boolean default true,
  sort_order  int  default 0,
  created_at  timestamptz default now()
);

create table public.credit_wallets (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null unique references public.users(id) on delete cascade,
  balance    int  not null default 0 check (balance >= 0),
  updated_at timestamptz default now()
);

create table public.credit_transactions (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references public.users(id) on delete cascade,
  type           text not null,             -- purchase | spend | refund | bonus | adjustment
  amount         int  not null,             -- positive = credit, negative = debit
  balance_after  int  not null,             -- wallet snapshot after this transaction
  description    text not null,
  reference_id   uuid,
  reference_type text,                      -- device | safe_trading | package | verified_seller | ...
  created_at     timestamptz default now()
);

create index credit_transactions_user_idx
  on public.credit_transactions(user_id, created_at desc);

create table public.topup_requests (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references public.users(id),
  package_id     uuid references public.credit_packages(id),
  credits        int  not null,             -- credits awarded on approval (incl bonus)
  amount_mmk     int  not null,
  payment_method text not null,             -- kbzpay | wavemoney | mpt | mytel | ooredoo | cash | agent
  payment_ref    text,
  screenshot_url text,
  status         text default 'pending',    -- pending | approved | rejected
  approved_by    uuid references public.users(id),
  approved_at    timestamptz,
  rejected_at    timestamptz,
  note           text,
  created_at     timestamptz default now()
);

create index topup_requests_status_idx
  on public.topup_requests(status, created_at desc);
create index topup_requests_user_idx
  on public.topup_requests(user_id, created_at desc);

-- ---------------------------------------------------------------------
-- 2. Row Level Security
-- ---------------------------------------------------------------------

alter table public.credit_wallets enable row level security;
create policy "Users read own wallet"
  on public.credit_wallets for select
  using (auth.uid() = user_id);
create policy "Admin read all wallets"
  on public.credit_wallets for select
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

alter table public.credit_transactions enable row level security;
create policy "Users read own transactions"
  on public.credit_transactions for select
  using (auth.uid() = user_id);
create policy "Admin read all transactions"
  on public.credit_transactions for select
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

alter table public.topup_requests enable row level security;
create policy "Users read own topup requests"
  on public.topup_requests for select
  using (auth.uid() = user_id);
create policy "Users insert own topup requests"
  on public.topup_requests for insert
  with check (auth.uid() = user_id);
create policy "Admin manage topup requests"
  on public.topup_requests for all
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

alter table public.credit_packages enable row level security;
create policy "Public read active packages"
  on public.credit_packages for select
  using (is_active = true);
create policy "Admin manage packages"
  on public.credit_packages for all
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

-- ---------------------------------------------------------------------
-- 3. Atomic RPC functions (server-only — execute revoked from clients)
-- ---------------------------------------------------------------------

create or replace function public.spend_credits(
  p_user_id        uuid,
  p_amount         int,
  p_description    text,
  p_reference_id   uuid   default null,
  p_reference_type text   default null
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_current_balance int;
  v_new_balance     int;
begin
  if p_amount is null or p_amount <= 0 then
    raise exception 'amount must be positive';
  end if;

  select balance into v_current_balance
  from public.credit_wallets
  where user_id = p_user_id
  for update;

  if not found then
    raise exception 'wallet not found for user %', p_user_id;
  end if;

  if v_current_balance < p_amount then
    raise exception 'insufficient credits: has %, needs %',
      v_current_balance, p_amount;
  end if;

  v_new_balance := v_current_balance - p_amount;

  update public.credit_wallets
     set balance    = v_new_balance,
         updated_at = now()
   where user_id   = p_user_id;

  insert into public.credit_transactions
    (user_id, type, amount, balance_after, description, reference_id, reference_type)
  values
    (p_user_id, 'spend', -p_amount, v_new_balance,
     p_description, p_reference_id, p_reference_type);
end;
$$;

create or replace function public.add_credits(
  p_user_id      uuid,
  p_amount       int,
  p_description  text,
  p_type         text  default 'purchase',
  p_reference_id uuid  default null
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_new_balance int;
begin
  if p_amount is null or p_amount <= 0 then
    raise exception 'amount must be positive';
  end if;

  insert into public.credit_wallets (user_id, balance)
  values (p_user_id, p_amount)
  on conflict (user_id) do update
    set balance    = credit_wallets.balance + p_amount,
        updated_at = now()
  returning balance into v_new_balance;

  insert into public.credit_transactions
    (user_id, type, amount, balance_after, description, reference_id)
  values
    (p_user_id, p_type, p_amount, v_new_balance, p_description, p_reference_id);
end;
$$;

revoke execute on function public.spend_credits(uuid, int, text, uuid, text) from public, anon, authenticated;
revoke execute on function public.add_credits(uuid, int, text, text, uuid)   from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 4. Seed data — Boss credit packages (MMK)
-- ---------------------------------------------------------------------

insert into public.credit_packages
  (name, name_my, credits, bonus, price_mmk, sort_order)
values
  ('Boss',         'ဘော့စ်',           100,    0,  1000, 1),
  ('Boss Plus',    'ဘော့စ် ပလပ်စ်',    500,   50,  5000, 2),
  ('Boss Pro',     'ဘော့စ် ပရို',      1000, 200, 10000, 3),
  ('Boss Pro Max', 'ဘော့စ် ပရို မက်', 3000, 500, 25000, 4);
