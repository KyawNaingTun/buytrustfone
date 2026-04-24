### 1.2 Supabase Database Design
 
Here is the database schema:
 
```sql
-- 1. Users profile (extends auth.users)
create table public.users (
  id uuid references auth.users(id) primary key,
  name text,
  avatar_url text,
  phone text,
  city text,
  state text,
  country text,
  fcm_token text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
 
-- 2. Reference tables
create table public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  logo_url text,
  created_at timestamptz default now()
);
 
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique
);
 
create table public.conditions (
  id uuid primary key default gen_random_uuid(),
  name text not null unique
);
 
-- 3. Devices
create table public.devices (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid references public.users(id) on delete cascade,
  title text not null,
  brand_id uuid references public.brands(id),
  model text,
  year int,
  description text,
  price numeric(10,2) not null,
  category_id uuid references public.categories(id),
  condition_id uuid references public.conditions(id),
  status text default 'pending',
  warranty text default 'none',
  store_warranty_months int default 0,
  has_certificate boolean default false,
  certificate_url text,
  specifications jsonb,
  features text[],
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
 
create table public.device_images (
  id uuid primary key default gen_random_uuid(),
  device_id uuid references public.devices(id) on delete cascade,
  url text not null,
  is_primary boolean default false,
  sort_order int default 0
);
 
-- 4. Chat
create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  device_id uuid references public.devices(id),
  buyer_id uuid references public.users(id),
  seller_id uuid references public.users(id),
  is_group_chat boolean default false,
  created_at timestamptz default now()
);
 
create table public.conversation_participants (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id) on delete cascade,
  user_id uuid references public.users(id) on delete cascade,
  role text not null,
  joined_at timestamptz default now(),
  unique(conversation_id, user_id)
);
 
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id) on delete cascade,
  sender_id uuid references public.users(id),
  content text not null,
  is_flagged boolean default false,
  created_at timestamptz default now()
);
 
-- 5. Ratings
create table public.ratings (
  id uuid primary key default gen_random_uuid(),
  rater_id uuid references public.users(id),
  ratee_id uuid references public.users(id),
  device_id uuid references public.devices(id),
  score int check (score between 1 and 5),
  comment text,
  created_at timestamptz default now()
);
 
-- 6. Safe trading
create table public.safe_trading_requests (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id),
  buyer_id uuid references public.users(id),
  seller_id uuid references public.users(id),
  admin_id uuid references public.users(id),
  status text default 'pending',
  payment_verified_at timestamptz,
  delivery_verified_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz default now()
);
```