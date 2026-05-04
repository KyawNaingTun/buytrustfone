-- Credit packages available for purchase
create table public.credit_packages (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,           -- 'Starter', 'Standard', 'Pro'
  credits     int  not null,           -- credits awarded
  price_mmk   int  not null,           -- price in Myanmar Kyat
  is_active   boolean default true,
  created_at  timestamptz default now()
);

-- Each user's credit balance
create table public.credit_wallets (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null unique references public.users(id) on delete cascade,
  balance     int  not null default 0,
  updated_at  timestamptz default now()
);

-- Every credit movement (purchases + spends)
-- Immutable ledger — never update or delete rows
create table public.credit_transactions (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.users(id) on delete cascade,
  type         text not null,  -- 'purchase' | 'spend' | 'refund' | 'bonus'
  amount       int  not null,  -- positive = credit, negative = debit
  balance_after int not null,  -- snapshot of balance after this transaction
  description  text not null,  -- 'Bought Standard package' | 'Safe Trading fee' | etc.
  reference_id uuid,           -- device_id, safe_trading_id, etc.
  reference_type text,         -- 'device' | 'safe_trading' | 'package'
  created_at   timestamptz default now()
);

-- Manual top-up requests (admin approves after cash received)
create table public.topup_requests (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references public.users(id),
  package_id      uuid references public.credit_packages(id),
  amount_mmk      int  not null,
  payment_method  text not null,  -- 'kbzpay' | 'wavemoney' | 'mpt' | 'cash' | 'agent'
  payment_ref     text,           -- screenshot reference / transaction ID they provide
  screenshot_url  text,           -- uploaded payment screenshot
  status          text default 'pending',  -- 'pending' | 'approved' | 'rejected'
  approved_by     uuid references public.users(id),  -- admin user id
  approved_at     timestamptz,
  note            text,           -- admin note on rejection
  created_at      timestamptz default now()
);
