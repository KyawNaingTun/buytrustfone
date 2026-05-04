# Credit Point System — Trustfone

> Revenue model designed for Myanmar market where online payment infrastructure is limited.
> Credits are purchased with cash/mobile wallet and spent on platform services only.
> Credits are NEVER transferred between users — platform services only.

---

## Overview

```
User buys credits (cash / KBZPay / Wave Money / MPT)
    → admin manually approves top-up
    → credits added to user wallet
    → user spends credits on platform features
        → Safe Trading fee
        → Featured listing
        → Verified Seller badge
        → Listing renewal
```

Device transactions remain cash-in-person. Credits are for platform services only.

---

## Credit Packages

| Package | Price (MMK) | Credits | Bonus |
|---|---|---|---|
| Boss | 1,000 | 100 | — |
| Boss Plus | 5,000 | 550 | +50 bonus |
| Boss Pro | 10,000 | 1,200 | +200 bonus |
| Boss Pro Max | 25,000 | 3,500 | +500 bonus |

---

## Credit Spend Rates

| Feature | Cost | Who Pays | Notes |
|---|---|---|---|
| Safe Trading request | 50 credits | Buyer | Charged on initiation |
| Safe Trading completion | 100 credits | Seller | Charged on completion |
| Featured listing (7 days) | 80 credits | Seller | Top of feed placement |
| Listing renewal (30 days) | 30 credits | Seller | After listing expires |
| Verified Seller badge (monthly) | 200 credits | Seller | Admin reviews ID |
| Urgent badge | 40 credits | Seller | "Selling fast" tag on card |

---

## Top-up Flow (Myanmar-specific)

```
1. User selects a credit package in the app
2. App shows payment details:
       KBZPay: 09-xxx-xxx-xxx (your number)
       Wave Money: 09-xxx-xxx-xxx
       Cash agent: [agent address]
3. User makes payment outside the app
4. User uploads payment screenshot or enters transaction reference
5. Request saved as 'pending' in topup_requests table
6. Admin receives notification: "New top-up request"
7. Admin verifies in KBZPay / Wave Money app
8. Admin clicks Approve in dashboard
9. Credits added to user wallet instantly
10. User receives push notification: "500 credits added to your wallet"
```

---

## Database Schema

### Step 1 — Credit packages

```sql
create table public.credit_packages (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,           -- 'Boss', 'Boss Plus', 'Boss Pro', 'Boss Pro Max'
  name_my     text not null,           -- Burmese translation
  credits     int  not null,           -- credits awarded on purchase
  bonus       int  not null default 0, -- bonus credits
  price_mmk   int  not null,           -- price in Myanmar Kyat
  is_active   boolean default true,
  sort_order  int  default 0,
  created_at  timestamptz default now()
);
```

### Step 2 — Credit wallets

```sql
create table public.credit_wallets (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null unique references public.users(id) on delete cascade,
  balance    int  not null default 0 check (balance >= 0),
  updated_at timestamptz default now()
);
```

### Step 3 — Credit transactions (immutable ledger)

```sql
-- Never update or delete rows — append only
create table public.credit_transactions (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references public.users(id) on delete cascade,
  type           text not null,
  -- 'purchase' | 'spend' | 'refund' | 'bonus' | 'adjustment'
  amount         int  not null,      -- positive = credit, negative = debit
  balance_after  int  not null,      -- wallet snapshot after this transaction
  description    text not null,      -- human-readable reason
  reference_id   uuid,               -- device_id, safe_trading_id, package_id
  reference_type text,               -- 'device' | 'safe_trading' | 'package'
  created_at     timestamptz default now()
);

create index credit_transactions_user_idx
  on public.credit_transactions(user_id, created_at desc);
```

### Step 4 — Top-up requests

```sql
create table public.topup_requests (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references public.users(id),
  package_id     uuid references public.credit_packages(id),
  credits        int  not null,        -- credits to be added on approval
  amount_mmk     int  not null,        -- amount user claims to have paid
  payment_method text not null,
  -- 'kbzpay' | 'wavemoney' | 'mpt' | 'mytel' | 'ooredoo' | 'cash' | 'agent'
  payment_ref    text,                 -- transaction ID from payment app
  screenshot_url text,                 -- uploaded proof of payment
  status         text default 'pending',
  -- 'pending' | 'approved' | 'rejected'
  approved_by    uuid references public.users(id),
  approved_at    timestamptz,
  rejected_at    timestamptz,
  note           text,                 -- admin note (visible to user on rejection)
  created_at     timestamptz default now()
);

create index topup_requests_status_idx
  on public.topup_requests(status, created_at desc);
create index topup_requests_user_idx
  on public.topup_requests(user_id, created_at desc);
```

### Step 5 — RLS

```sql
-- Wallets
alter table public.credit_wallets enable row level security;
create policy "Users read own wallet"
  on public.credit_wallets for select
  using (auth.uid() = user_id);

-- Transactions
alter table public.credit_transactions enable row level security;
create policy "Users read own transactions"
  on public.credit_transactions for select
  using (auth.uid() = user_id);

-- Top-up requests
alter table public.topup_requests enable row level security;
create policy "Users read own topup requests"
  on public.topup_requests for select
  using (auth.uid() = user_id);
create policy "Users insert own topup requests"
  on public.topup_requests for insert
  with check (auth.uid() = user_id);

-- Credit packages (public read)
alter table public.credit_packages enable row level security;
create policy "Public read active packages"
  on public.credit_packages for select
  using (is_active = true);
create policy "Admin manage packages"
  on public.credit_packages for all
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

-- Admin access to wallets and transactions
create policy "Admin read all wallets"
  on public.credit_wallets for select
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);
create policy "Admin read all transactions"
  on public.credit_transactions for select
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);
create policy "Admin manage topup requests"
  on public.topup_requests for all
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);
```

---

## PostgreSQL Atomic Functions

These prevent race conditions. Balance can never go negative.

### Spend credits

```sql
create or replace function public.spend_credits(
  p_user_id        uuid,
  p_amount         int,
  p_description    text,
  p_reference_id   uuid   default null,
  p_reference_type text   default null
) returns void as $$
declare
  v_current_balance int;
  v_new_balance     int;
begin
  -- Lock the wallet row to prevent concurrent updates
  select balance into v_current_balance
  from public.credit_wallets
  where user_id = p_user_id
  for update;

  -- Wallet not found
  if not found then
    raise exception 'wallet not found for user %', p_user_id;
  end if;

  -- Insufficient balance
  if v_current_balance < p_amount then
    raise exception 'insufficient credits: has %, needs %',
      v_current_balance, p_amount;
  end if;

  v_new_balance := v_current_balance - p_amount;

  -- Deduct from wallet
  update public.credit_wallets
  set balance    = v_new_balance,
      updated_at = now()
  where user_id  = p_user_id;

  -- Append to immutable ledger
  insert into public.credit_transactions
    (user_id, type, amount, balance_after, description, reference_id, reference_type)
  values
    (p_user_id, 'spend', -p_amount, v_new_balance,
     p_description, p_reference_id, p_reference_type);
end;
$$ language plpgsql;
```

### Add credits

```sql
create or replace function public.add_credits(
  p_user_id      uuid,
  p_amount       int,
  p_description  text,
  p_type         text  default 'purchase',
  p_reference_id uuid  default null
) returns void as $$
declare
  v_new_balance int;
begin
  -- Create wallet if first credit purchase, otherwise increment
  insert into public.credit_wallets (user_id, balance)
  values (p_user_id, p_amount)
  on conflict (user_id) do update
    set balance    = credit_wallets.balance + p_amount,
        updated_at = now()
  returning balance into v_new_balance;

  -- Append to ledger
  insert into public.credit_transactions
    (user_id, type, amount, balance_after, description, reference_id)
  values
    (p_user_id, p_type, p_amount, v_new_balance, p_description, p_reference_id);
end;
$$ language plpgsql;
```

---

## Seed Data

```sql
-- Credit packages
insert into public.credit_packages
  (name, name_my, credits, bonus, price_mmk, sort_order)
values
  ('Boss',         'ဘော့စ်',          100,    0, 1000,  1),
  ('Boss Plus',    'ဘော့စ် ပလပ်စ်',  500,   50, 5000,  2),
  ('Boss Pro',     'ဘော့စ် ပရို',     1000,  200, 10000, 3),
  ('Boss Pro Max', 'ဘော့စ် ပရို မက်', 3000,  500, 25000, 4);
```

---

## Tables Constants Update

```typescript
// shared/supabase/tables.ts — add these
export const Tables = {
  // ... existing ...
  creditPackages:    'credit_packages',
  creditWallets:     'credit_wallets',
  creditTransactions: 'credit_transactions',
  topupRequests:     'topup_requests',
} as const
```

---

## api_app — Credits Service

```typescript
// features/credits/credits.service.ts
import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables }                    from '../../shared/supabase/tables'
import { AppError }                  from '../../shared/errors/app-error'

interface SpendCreditsParams {
  userId:         string
  amount:         number
  description:    string
  referenceId?:   string
  referenceType?: string
}

interface AddCreditsParams {
  userId:       string
  amount:       number
  description:  string
  type?:        'purchase' | 'refund' | 'bonus' | 'adjustment'
  referenceId?: string
}

export class CreditsService {

  async spend(params: SpendCreditsParams): Promise<void> {
    const supabase = createSupabaseAdminClient()
    const { error } = await supabase.rpc('spend_credits', {
      p_user_id:        params.userId,
      p_amount:         params.amount,
      p_description:    params.description,
      p_reference_id:   params.referenceId   ?? null,
      p_reference_type: params.referenceType ?? null,
    })

    if (error) {
      if (error.message.includes('insufficient')) {
        throw new AppError('Insufficient credits', 402, 'INSUFFICIENT_CREDITS')
      }
      if (error.message.includes('wallet not found')) {
        throw new AppError('Credit wallet not found', 404, 'WALLET_NOT_FOUND')
      }
      throw new AppError(error.message)
    }
  }

  async add(params: AddCreditsParams): Promise<void> {
    const supabase = createSupabaseAdminClient()
    const { error } = await supabase.rpc('add_credits', {
      p_user_id:     params.userId,
      p_amount:      params.amount,
      p_description: params.description,
      p_type:        params.type        ?? 'purchase',
      p_reference_id: params.referenceId ?? null,
    })
    if (error) throw new AppError(error.message)
  }

  async getBalance(userId: string): Promise<number> {
    const supabase = createSupabaseAdminClient()
    const { data } = await supabase
      .from(Tables.creditWallets)
      .select('balance')
      .eq('user_id', userId)
      .single()
    return data?.balance ?? 0
  }

  async getTransactions(userId: string, limit = 50) {
    const supabase = createSupabaseAdminClient()
    const { data } = await supabase
      .from(Tables.creditTransactions)
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .limit(limit)
    return data ?? []
  }

  async hasEnough(userId: string, amount: number): Promise<boolean> {
    const balance = await this.getBalance(userId)
    return balance >= amount
  }
}

export const creditsService = new CreditsService()
```

---

## api_app — Top-up Service

```typescript
// features/credits/topup.service.ts
export class TopupService {

  async createRequest(params: {
    userId:        string
    packageId:     string
    paymentMethod: string
    paymentRef?:   string
    screenshotUrl?: string
  }) {
    const supabase = createSupabaseAdminClient()

    // Fetch package details
    const { data: pkg } = await supabase
      .from(Tables.creditPackages)
      .select('credits, bonus, price_mmk, name')
      .eq('id', params.packageId)
      .eq('is_active', true)
      .single()

    if (!pkg) throw new NotFoundError('Package not found or inactive')

    const { data: request, error } = await supabase
      .from(Tables.topupRequests)
      .insert({
        user_id:        params.userId,
        package_id:     params.packageId,
        credits:        pkg.credits + pkg.bonus,
        amount_mmk:     pkg.price_mmk,
        payment_method: params.paymentMethod,
        payment_ref:    params.paymentRef    ?? null,
        screenshot_url: params.screenshotUrl ?? null,
        status:         'pending',
      })
      .select()
      .single()

    if (error) throw new AppError(error.message)

    // Notify admins
    const admins = await this.getAdminUserIds()
    await notificationsService.sendToMany(admins, {
      key:    'credits.topup_requested',
      params: { user_id: params.userId, package: pkg.name },
      data:   { topup_request_id: request.id },
    })

    return request
  }

  async approveRequest(requestId: string, adminId: string) {
    const supabase = createSupabaseAdminClient()

    const { data: request } = await supabase
      .from(Tables.topupRequests)
      .select('*')
      .eq('id', requestId)
      .single()

    if (!request)                    throw new NotFoundError('Request not found')
    if (request.status !== 'pending') throw new ConflictError(`Already ${request.status}`)

    // Add credits to user wallet
    await creditsService.add({
      userId:      request.user_id,
      amount:      request.credits,
      description: `Top-up approved — ${request.credits} credits`,
      type:        'purchase',
      referenceId: requestId,
    })

    // Mark request as approved
    await supabase
      .from(Tables.topupRequests)
      .update({
        status:      'approved',
        approved_by: adminId,
        approved_at: new Date().toISOString(),
      })
      .eq('id', requestId)

    // Notify user
    await notificationsService.send({
      userId:  request.user_id,
      key:     'credits.topup_approved',
      params:  { amount: String(request.credits) },
      data:    { topup_request_id: requestId },
    })
  }

  async rejectRequest(requestId: string, adminId: string, note: string) {
    const supabase = createSupabaseAdminClient()

    const { data: request } = await supabase
      .from(Tables.topupRequests)
      .select('user_id, status')
      .eq('id', requestId)
      .single()

    if (!request)                    throw new NotFoundError('Request not found')
    if (request.status !== 'pending') throw new ConflictError(`Already ${request.status}`)

    await supabase
      .from(Tables.topupRequests)
      .update({
        status:      'rejected',
        approved_by: adminId,
        rejected_at: new Date().toISOString(),
        note,
      })
      .eq('id', requestId)

    // Notify user with rejection reason
    await notificationsService.send({
      userId: request.user_id,
      key:    'credits.topup_rejected',
      params: { reason: note },
      data:   { topup_request_id: requestId },
    })
  }
}
```

---

## api_app — Where Credits Are Charged

```typescript
// Safe Trading — buyer initiates request
await creditsService.spend({
  userId:        buyerId,
  amount:        50,
  description:   'Safe Trading request fee',
  referenceId:   request.id,
  referenceType: 'safe_trading',
})

// Safe Trading — seller on completion
await creditsService.spend({
  userId:        sellerId,
  amount:        100,
  description:   `Safe Trading fee — ${device.title}`,
  referenceId:   request.id,
  referenceType: 'safe_trading',
})

// Featured listing
await creditsService.spend({
  userId:        sellerId,
  amount:        80,
  description:   `Featured listing — ${device.title}`,
  referenceId:   device.id,
  referenceType: 'device',
})

// Listing renewal
await creditsService.spend({
  userId:        sellerId,
  amount:        30,
  description:   `Listing renewal — ${device.title}`,
  referenceId:   device.id,
  referenceType: 'device',
})

// Verified Seller badge (monthly)
await creditsService.spend({
  userId:        sellerId,
  amount:        200,
  description:   'Verified Seller badge — monthly',
  referenceType: 'verified_seller',
})
```

---

## Notification Keys — Add These

```typescript
// Add to NotificationTemplates in notification_templates.dart

// ─── EN ──────────────────────────────────────────────────────────────────────
'credits.topup_approved': NotificationTemplate(
  title: (_) => '✅ Credits Added',
  body:  (p) => '${p['amount']} credits have been added to your wallet.',
),
'credits.topup_rejected': NotificationTemplate(
  title: (_) => 'Top-up Request Declined',
  body:  (p) => 'Your top-up was declined. Reason: ${p['reason']}',
),
'credits.low_balance': NotificationTemplate(
  title: (_) => 'Low Credit Balance',
  body:  (p) => 'You have ${p['balance']} credits remaining. Top up to continue.',
),

// ─── MY ──────────────────────────────────────────────────────────────────────
'credits.topup_approved': NotificationTemplate(
  title: (_) => '✅ ကရက်ဒစ် ထည့်ပြီးပြီ',
  body:  (p) => '${p['amount']} ကရက်ဒစ် သင်၏ ပိုက်ဆံအိတ်သို့ ထည့်ပြီးဖြစ်သည်။',
),
'credits.topup_rejected': NotificationTemplate(
  title: (_) => 'ငွေဖြည့်မှု ငြင်းဆိုပြီး',
  body:  (p) => 'သင်၏ ငွေဖြည့်မှုကို ငြင်းဆိုသည်။ အကြောင်း: ${p['reason']}',
),
'credits.low_balance': NotificationTemplate(
  title: (_) => 'ကရက်ဒစ် နည်းနေသည်',
  body:  (p) => 'ကရက်ဒစ် ${p['balance']} ကျန်သည်။ ဆက်လက်အသုံးပြုရန် ငွေဖြည့်ပါ။',
),
```

---

## mobile_app — Credit Wallet

### Model

```dart
// lib/features/credits/domain/models/credit_wallet_model.dart
class CreditWalletModel {
  final String  id;
  final String  userId;
  final int     balance;
  final DateTime updatedAt;

  const CreditWalletModel({
    required this.id,
    required this.userId,
    required this.balance,
    required this.updatedAt,
  });

  factory CreditWalletModel.fromJson(Map<String, dynamic> json) =>
    CreditWalletModel(
      id:        json['id']         as String,
      userId:    json['user_id']    as String,
      balance:   json['balance']    as int,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
}

// Credit transaction model
class CreditTransactionModel {
  final String   id;
  final String   type;       // 'purchase' | 'spend' | 'refund' | 'bonus'
  final int      amount;     // positive or negative
  final int      balanceAfter;
  final String   description;
  final DateTime createdAt;

  bool get isCredit => amount > 0;
  bool get isDebit  => amount < 0;

  const CreditTransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    required this.description,
    required this.createdAt,
  });

  factory CreditTransactionModel.fromJson(Map<String, dynamic> json) =>
    CreditTransactionModel(
      id:           json['id']            as String,
      type:         json['type']          as String,
      amount:       json['amount']        as int,
      balanceAfter: json['balance_after'] as int,
      description:  json['description']   as String,
      createdAt:    DateTime.parse(json['created_at'] as String),
    );
}
```

### Provider

```dart
// lib/features/credits/domain/providers/credits_provider.dart
@riverpod
Future<CreditWalletModel?> creditWallet(CreditWalletRef ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId   = ref.watch(currentUserProvider)?.id;
  if (userId == null) return null;

  final response = await supabase
    .from('credit_wallets')
    .select()
    .eq('user_id', userId)
    .maybeSingle();

  if (response == null) return null;
  return CreditWalletModel.fromJson(response);
}

@riverpod
Future<List<CreditTransactionModel>> creditTransactions(
  CreditTransactionsRef ref,
) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId   = ref.watch(currentUserProvider)?.id;
  if (userId == null) return [];

  final response = await supabase
    .from('credit_transactions')
    .select()
    .eq('user_id', userId)
    .order('created_at', ascending: false)
    .limit(50);

  return (response as List)
    .map((e) => CreditTransactionModel.fromJson(e))
    .toList();
}

@riverpod
Future<List<Map<String, dynamic>>> creditPackages(
  CreditPackagesRef ref,
) async {
  final supabase = ref.watch(supabaseClientProvider);
  final response = await supabase
    .from('credit_packages')
    .select()
    .eq('is_active', true)
    .order('sort_order');
  return List<Map<String, dynamic>>.from(response);
}
```

### Wallet Screen

```dart
// lib/features/credits/presentation/screens/wallet_screen.dart
// Shows:
// ┌──────────────────────────────────────┐
// │  Your Balance                        │
// │  1,200 credits                       │ ← large prominent number
// │  [Buy Credits]                       │
// ├──────────────────────────────────────┤
// │  Transaction History                 │
// │  ✅ +500  Top-up approved   2h ago   │
// │  💸 -50   Safe Trading fee  1d ago   │
// │  💸 -80   Featured listing  3d ago   │
// └──────────────────────────────────────┘
```

### Buy Credits Sheet

```dart
// lib/features/credits/presentation/screens/buy_credits_screen.dart
// Shows all active credit packages as selectable cards
// On select → TopupRequestScreen:
//   1. Select payment method (KBZPay / Wave Money / MPT / Cash)
//   2. Show payment details (admin phone number / agent address)
//   3. Upload screenshot or enter transaction reference
//   4. Submit → shows "Under review — usually approved within 30 minutes"
```

### Nav Bar Balance Indicator

```dart
// Show in app nav bar — persistent reminder
Consumer(
  builder: (context, ref, _) {
    final wallet = ref.watch(creditWalletProvider);
    return wallet.when(
      data: (w) => Row(
        children: [
          const Icon(Icons.toll_outlined, size: 16),
          const SizedBox(width: 4),
          Text(
            '${w?.balance ?? 0}',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
      loading: () => const SizedBox(),
      error:   (_, __) => const SizedBox(),
    );
  },
),
```

---

## admin_app — Top-up Management

```typescript
// app/(dashboard)/credits/page.tsx
// Tabs: [Pending ●] [Approved] [Rejected]
//
// Pending tab — most important, needs quick action
// Each row shows:
// - User avatar + name
// - Package name + credits
// - Amount (MMK) + payment method
// - Screenshot thumbnail (click to expand fullscreen)
// - Transaction reference
// - Time since submitted
// - [Approve] [Reject] buttons

// Server Actions
export async function approveTopup(requestId: string) {
  const response = await fetch(
    `${process.env.BACKEND_API_URL}/api/credits/topup/${requestId}/approve`,
    {
      method:  'POST',
      headers: { Authorization: `Bearer ${await getAdminToken()}` },
    }
  )
  if (!response.ok) throw new Error('Approval failed')
  revalidatePath('/credits')
}

export async function rejectTopup(requestId: string, note: string) {
  const response = await fetch(
    `${process.env.BACKEND_API_URL}/api/credits/topup/${requestId}/reject`,
    {
      method:  'POST',
      headers: {
        Authorization:  `Bearer ${await getAdminToken()}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ note }),
    }
  )
  if (!response.ok) throw new Error('Rejection failed')
  revalidatePath('/credits')
}
```

### Admin Dashboard Metrics

```
/dashboard page — add these credit metrics:
- Pending top-up requests (count — with alert badge if > 0)
- Total credits sold this month
- Total credits spent this month
- Top-up revenue this month (MMK)
```

---

## Supported Payment Methods

| Method | Notes |
|---|---|
| KBZPay | Most popular mobile wallet in Myanmar |
| Wave Money | Widely used, especially outside Yangon |
| MPT Money | MPT SIM users |
| Mytel Pay | Mytel SIM users |
| Ooredoo Money | Ooredoo SIM users |
| Cash agent | Physical hand-off for users without mobile wallets |

Display your payment number / agent address clearly in the app when user selects their method.

---

## Launch Strategy

**Phase 1 — Launch with only two spend options:**
1. Safe Trading fee (50 credits buyer + 100 credits seller on completion)
2. Featured listing (80 credits for 7 days)

Validate that users will actually buy credits before building the full suite.

**Phase 2 — Add after first 50 top-up requests:**
- Verified Seller badge
- Listing renewal
- Urgent badge

**Phase 3 — Automate when volume justifies it:**
- KBZPay merchant API integration (auto-verify payments)
- Wave Money merchant API
- No more manual approval needed

---

## Key Rules

| Rule | Detail |
|---|---|
| Credits are platform-only | Never allow user-to-user credit transfers |
| Atomic spend function | Always use `spend_credits()` RPC — never raw SQL |
| Immutable ledger | Never UPDATE or DELETE credit_transactions rows |
| Check balance before charging | Call `hasEnough()` before `spend()` in service logic |
| Refund on Safe Trading fail | If admin rejects a Safe Trading request, refund buyer's 50 credits |
| Low balance notification | Warn user when balance drops below 50 credits |
| Screenshot required | Do not accept top-up requests without payment proof |
| Manual approval at launch | Automate only after KBZPay merchant API is set up |
