-- =====================================================================
-- Credit spend rates — admin-editable per-feature credit costs.
-- Applied via Supabase migrations:
--   credit_spend_rates_table
--   credit_spend_rates_seed
-- =====================================================================

create table public.credit_spend_rates (
  key         text primary key,
  amount      int  not null check (amount >= 0),
  label       text not null,
  description text,
  updated_at  timestamptz default now(),
  updated_by  uuid references public.users(id)
);

alter table public.credit_spend_rates enable row level security;

create policy "Public read spend rates"
  on public.credit_spend_rates for select
  using (true);

create policy "Admin manage spend rates"
  on public.credit_spend_rates for all
  using (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text)
  with check (((auth.jwt() -> 'app_metadata'::text) ->> 'role'::text) = 'admin'::text);

create or replace function public.touch_credit_spend_rates_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger credit_spend_rates_set_updated_at
  before update on public.credit_spend_rates
  for each row execute function public.touch_credit_spend_rates_updated_at();

insert into public.credit_spend_rates (key, amount, label, description) values
  ('safe_trading_buyer',     50,
   'Safe Trading — buyer fee',
   'Charged when a buyer initiates a Safe Trading request.'),
  ('safe_trading_seller',    100,
   'Safe Trading — seller fee',
   'Charged when a Safe Trading is marked completed by an admin.'),
  ('featured_listing',       80,
   'Featured listing (7 days)',
   'Promotes a device to the top of the feed for 7 days.'),
  ('listing_renewal',        30,
   'Listing renewal (30 days)',
   'Re-activates an expired listing for 30 more days.'),
  ('verified_seller_badge', 200,
   'Verified Seller badge (monthly)',
   'Monthly fee after admin verifies the seller''s ID.'),
  ('urgent_badge',           40,
   'Urgent badge',
   '"Selling fast" tag shown on the device card.')
on conflict (key) do nothing;
