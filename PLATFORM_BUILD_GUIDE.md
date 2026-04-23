# Platform Build Guide — Second-Hand Mobile Phone Marketplace

> Follow phases in order. Each phase produces working, testable output before moving to the next.
> Estimated total: 10–14 weeks for a solo developer.

---

## Phase Overview

```
Phase 1 → Infrastructure & Supabase Setup         (Week 1)
Phase 2 → API Backend (api_app)                   (Week 2–3)
Phase 3 → Mobile App — Foundation (mobile_app)    (Week 3–4)
Phase 4 → Mobile App — Core Features              (Week 5–7)
Phase 5 → Admin Dashboard (admin_app)             (Week 8–9)
Phase 6 → AI Agent & Search                       (Week 10–11)
Phase 7 → Safe Trading Flow                       (Week 12)
Phase 8 → Payments & Notifications                (Week 13)
Phase 9 → Testing, Polish & Launch Prep           (Week 14)
```

---

## Phase 1 — Infrastructure & Supabase Setup

> Goal: All three apps can connect to a working Supabase project with correct schema.

### 1.1 Create Supabase Project

1. Go to https://supabase.com and create a new project
2. Save these values — you will need them in every app:
   - `Project URL`
   - `anon / public key`
   - `service_role key` (keep secret — API backend only)
3. Enable the following in Supabase dashboard:
   - **Authentication → Providers:** Email, Google, Facebook, Phone
   - **Realtime:** Enable for `messages`, `conversations`, `conversation_participants` tables
   - **Storage:** Create two buckets — `device-images` (public), `avatars` (public), `certificates` (private)

### 1.2 Run Database Migrations

Run the following SQL in Supabase **SQL Editor** in this exact order:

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

### 1.3 Seed Reference Data

```sql
-- Seed categories
insert into public.categories (name) values
  ('Smartphone'), ('Tablet');

-- Seed conditions
insert into public.conditions (name) values
  ('New'), ('Like New'), ('Good'), ('Fair'), ('Poor');

-- Seed brands
insert into public.brands (name) values
  ('Apple'), ('Samsung'), ('Google'), ('Xiaomi'),
  ('OPPO'), ('Vivo'), ('OnePlus'), ('Huawei'), ('Other');
```

### 1.4 Enable Row Level Security (RLS)

```sql
-- Enable RLS on all tables
alter table public.users enable row level security;
alter table public.devices enable row level security;
alter table public.device_images enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_participants enable row level security;
alter table public.messages enable row level security;
alter table public.ratings enable row level security;
alter table public.safe_trading_requests enable row level security;

-- Users: read anyone, write self
create policy "Public profiles" on public.users for select using (true);
create policy "Users update own profile" on public.users for update using (auth.uid() = id);
create policy "Users insert own profile" on public.users for insert with check (auth.uid() = id);

-- Devices: anyone reads active, owner manages own
create policy "Anyone reads active devices" on public.devices for select
  using (status = 'active' or seller_id = auth.uid() or auth.jwt() ->> 'role' = 'admin');
create policy "Sellers insert devices" on public.devices for insert
  with check (auth.uid() = seller_id);
create policy "Sellers update own devices" on public.devices for update
  using (auth.uid() = seller_id or auth.jwt() ->> 'role' = 'admin');
create policy "Admins delete devices" on public.devices for delete
  using (auth.uid() = seller_id or auth.jwt() ->> 'role' = 'admin');

-- Messages: participants only
create policy "Participants read messages" on public.messages for select
  using (exists (
    select 1 from public.conversation_participants cp
    where cp.conversation_id = messages.conversation_id and cp.user_id = auth.uid()
  ));
create policy "Participants send messages" on public.messages for insert
  with check (sender_id = auth.uid() and exists (
    select 1 from public.conversation_participants cp
    where cp.conversation_id = messages.conversation_id and cp.user_id = auth.uid()
  ));

-- Brands, categories, conditions: public read
create policy "Public read brands" on public.brands for select using (true);
create policy "Public read categories" on public.categories for select using (true);
create policy "Public read conditions" on public.conditions for select using (true);
```

### 1.5 Set Up Admin User

```sql
-- After creating your admin account via Supabase Auth,
-- run this to grant admin role (replace with your admin user id)
update auth.users
set raw_app_meta_data = raw_app_meta_data || '{"role": "admin"}'
where email = 'your-admin@email.com';
```

### 1.6 Auto-create User Profile on Signup

```sql
-- Trigger to auto-insert into public.users when auth.users is created
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.users (id, name, avatar_url)
  values (new.id, new.raw_user_meta_data->>'name', new.raw_user_meta_data->>'avatar_url');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
```

### 1.7 Generate TypeScript Types (for api_app and admin_app)

```bash
# Install Supabase CLI
brew install supabase/tap/supabase

# Login
supabase login

# Generate types (run from api_app and admin_app roots)
npx supabase gen types typescript \
  --project-id mkbumqduyekiduwlnano \
  --schema public \
  > src/types/database.types.ts
```

**✅ Phase 1 complete when:** You can connect to Supabase from a test script and query the `brands` table successfully.

---

## Phase 2 — API Backend (api_app)

> Goal: All API endpoints running locally, tested with a REST client (Bruno/Postman/curl).

### 2.1 Project Setup

```bash
cd api_app
bun init      # if not already initialized
bun add express @supabase/supabase-js @anthropic-ai/sdk \
    @elastic/elasticsearch ioredis firebase-admin stripe \
    zod pino pino-pretty helmet cors jsonwebtoken
bun add -d typescript @types/express @types/cors @types/node \
    @types/jsonwebtoken
```

Create `tsconfig.json`:
```json
{
  "compilerOptions": {
    "target": "ESNext",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "exactOptionalPropertyTypes": true,
    "outDir": "dist",
    "rootDir": "src"
  },
  "include": ["src"]
}
```

### 2.2 Claude Code Tasks — api_app

Open terminal in `api_app`, run `claude`, then give these prompts **one at a time**:

```
Read CLAUDE.md fully. Then create the project skeleton:
src/index.ts, src/app.ts, src/config/env.ts following the patterns in CLAUDE.md.
```

```
Create all config files: src/config/supabase.ts, src/config/redis.ts,
src/config/anthropic.ts, src/config/firebase.ts following CLAUDE.md.
```

```
Create all middleware: auth.middleware.ts, admin.middleware.ts,
rate-limit.middleware.ts, contact-guard.middleware.ts,
validate.middleware.ts, error.middleware.ts following CLAUDE.md.
```

```
Create the shared utilities: shared/errors/app-error.ts,
shared/errors/http-errors.ts, shared/utils/async-handler.ts,
shared/utils/logger.ts, shared/utils/contact-guard.ts,
shared/supabase/tables.ts following CLAUDE.md.
```

```
Create the AI Agent feature: features/ai-agent/ai-agent.schema.ts,
ai-agent.service.ts, ai-agent.controller.ts, ai-agent.router.ts
following CLAUDE.md. Include the full system prompt.
```

```
Create the chat feature: features/chat/chat.schema.ts,
chat.service.ts, chat.controller.ts, chat.router.ts following CLAUDE.md.
Apply contactGuardMiddleware on the send message route.
```

```
Create the safe trading feature: features/safe-trading/safe-trading.schema.ts,
safe-trading.service.ts, safe-trading.controller.ts, safe-trading.router.ts
following CLAUDE.md. Implement all state transitions including acceptRequest
which adds admin to conversation_participants.
```

```
Create the search feature: features/search/search.schema.ts,
search.service.ts, search.controller.ts, search.router.ts following CLAUDE.md.
```

```
Create the sync feature (Elasticsearch sync from Supabase webhooks):
features/sync/sync.service.ts, sync.controller.ts, sync.router.ts
following CLAUDE.md.
```

```
Create the notifications service: features/notifications/notifications.service.ts
following CLAUDE.md.
```

```
Create the payments feature: features/payments/payments.service.ts,
payments.controller.ts, payments.router.ts following CLAUDE.md.
Register the Stripe webhook route BEFORE express.json() in app.ts.
```

### 2.3 Create .env File

```bash
cp .env.example .env
# Fill in all values from your Supabase project
```

### 2.4 Run and Test

```bash
bun run dev
```

Test each endpoint with Bruno or curl:

```bash
# Health check
curl http://localhost:3000/health

# Test auth middleware (should return 401)
curl -X POST http://localhost:3000/api/ai-agent/message

# Test Auth
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"YOUR_EMAIL","password":"YOUR_PASSWORD"}'

# Test with valid token (copy from Supabase Auth → Users → your test user)
curl -X POST http://localhost:3000/api/ai-agent/message \
  -H "Authorization: Bearer YOUR_JWT" \
  -H "Content-Type: application/json" \
  -d '{"session_id":"test-uuid","message":"I want to sell my iPhone","history":[]}'
```

**✅ Phase 2 complete when:** All endpoints respond correctly (auth protected, AI Agent returns a reply, contact guard blocks phone numbers).

---

## Phase 3 — Mobile App Foundation (mobile_app)

> Goal: App runs on simulator, auth works end-to-end, basic navigation in place.

### 3.1 Install Dependencies

```bash
cd mobile_app
fvm flutter pub add supabase_flutter flutter_riverpod riverpod_annotation \
    go_router google_sign_in flutter_facebook_auth dio freezed_annotation \
    json_annotation fpdart app_links shared_preferences \
    flutter_secure_storage intl uuid cached_network_image \
    image_picker flutter_image_compress

fvm flutter pub add --dev build_runner riverpod_generator freezed json_serializable
```

### 3.2 Claude Code Tasks — mobile_app Foundation

```
Read CLAUDE.md fully. Then create the project foundation:
main.dart with Supabase.initialize(), app.dart with GoRouter and ProviderScope,
and shared/providers/supabase_provider.dart following CLAUDE.md.
```

```
Create core constants: core/constants/app_constants.dart
and core/constants/supabase_constants.dart following CLAUDE.md.
```

```
Create core errors: core/errors/app_exception.dart and core/errors/failure.dart
following CLAUDE.md.
```

```
Create the contact info guard utility: core/utils/contact_info_guard.dart
following CLAUDE.md. Include all regex patterns for phone, email, Line ID, Telegram.
```

```
Create the auth feature: features/auth/data/auth_repository.dart,
features/auth/domain/models/user_model.dart,
features/auth/domain/providers/auth_provider.dart,
and all three auth screens (login, register, forgot password) following CLAUDE.md.
```

```
Add Google OAuth and Phone OTP sign-in to the auth feature.
Configure deep link handling in auth_repository.dart using app_links.
```

```
Create the GoRouter configuration in app.dart with all routes from CLAUDE.md.
Add auth redirect logic: unauthenticated users go to /auth/login.
```

### 3.3 Configure Platform Auth

**Android** — add to `android/app/src/main/AndroidManifest.xml`:
```xml
<intent-filter>
  <action android:name="android.intent.action.VIEW"/>
  <category android:name="android.intent.category.DEFAULT"/>
  <category android:name="android.intent.category.BROWSABLE"/>
  <data android:scheme="io.supabase.yourapp" android:host="login-callback"/>
</intent-filter>
```

**iOS** — add to `ios/Runner/Info.plist`:
```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array><string>io.supabase.yourapp</string></array>
  </dict>
</array>
```

### 3.4 Run

```bash
fvm flutter run
```

**✅ Phase 3 complete when:** App launches, user can register, log in with email, and see the (empty) devices feed screen.

---

## Phase 4 — Mobile App Core Features

> Goal: Buyers can browse devices. Sellers can create devices. Chat works between users.

### 4.1 Claude Code Tasks — Devices

```
Create the devices feature following CLAUDE.md:
features/devices/domain/models/device_model.dart (with DeviceSpecsModel,
DeviceImageModel), features/devices/data/device_repository.dart,
features/devices/domain/providers/device_provider.dart.
```

```
Create the device screens: devices_feed_screen.dart (paginated list),
device_detail_screen.dart (full info + images + contact seller button),
create_device_screen.dart (multi-step form with image upload),
my_devices_screen.dart (seller's own devices with status badges).
```

```
Create shared/widgets/device_card.dart — compact card widget used in
the feed and search results. Show primary image, title, price, condition badge.
```

### 4.2 Claude Code Tasks — Chat

```
Create the chat feature following CLAUDE.md:
features/chat/domain/models/message_model.dart,
features/chat/data/chat_realtime_source.dart with Supabase Realtime subscription,
features/chat/data/chat_repository.dart (calls api_app POST /api/chat/message),
features/chat/domain/providers/chat_provider.dart.
```

```
Create features/chat/presentation/screens/chat_screen.dart.
It must support both 1-on-1 and group chat modes (check is_group_chat flag).
For group chat: show participant avatars at the top, role badge (BUYER/SELLER/ADMIN)
next to each message sender, and a 'Safe Trading Active' banner.
```

### 4.3 Claude Code Tasks — Profile & Ratings

```
Create the profile feature: profile screen showing user info, avatar upload,
editable name/city/country. Use Supabase Storage for avatar upload.
```

```
Create the ratings feature: RatingModel, rating display on user profiles,
and a post-trade rating form (shown after a safe trading request completes).
```

### 4.4 Claude Code Tasks — Search

```
Create the search feature: search_screen.dart with a filter panel
(brand, category, condition, price range, specs). Calls api_app
GET /api/search/devices. Show results in the same device_card.dart widget.
```

**✅ Phase 4 complete when:** Full buyer–seller flow works — seller lists a device, buyer finds it via search, buyer opens chat, they exchange messages (contact info is blocked).

---

## Phase 5 — Admin Dashboard (admin_app)

> Goal: Admin can log in, view and approve/reject devices, manage brands/categories.

### 5.1 Project Setup

```bash
cd admin_app
npx create-next-app@latest . --typescript --tailwind --app --src-dir --import-alias "@/*"
bun add @supabase/supabase-js @supabase/ssr @tanstack/react-query \
    @tanstack/react-table react-hook-form @hookform/resolvers \
    zod zustand recharts lucide-react sonner clsx tailwind-merge date-fns
npx shadcn@latest init
```

### 5.2 Claude Code Tasks — admin_app Foundation

```
Read CLAUDE.md fully. Create the Supabase client files:
src/lib/supabase/server.ts and src/lib/supabase/client.ts
following CLAUDE.md exactly. Then create src/middleware.ts
with session refresh and admin role check.
```

```
Create src/lib/constants/tables.ts and src/lib/constants/routes.ts
following CLAUDE.md.
```

```
Create the root layout src/app/layout.tsx with providers,
the login page src/app/(auth)/login/page.tsx with Server Action,
and the dashboard shell src/app/(dashboard)/layout.tsx
with sidebar.tsx and topbar.tsx.
```

```
Create the dashboard overview page src/app/(dashboard)/dashboard/page.tsx
showing: total devices by status, pending devices count, new users (7d),
active safe trading requests. Use Recharts for a devices-by-status bar chart.
```

### 5.3 Claude Code Tasks — Device Management

```
Create the devices management section:
src/app/(dashboard)/devices/page.tsx (Server Component, fetches all devices),
_components/device-table.tsx (TanStack Table with status filter, bulk actions),
_components/device-status-badge.tsx,
src/app/(dashboard)/devices/[id]/page.tsx (detail with approve/reject buttons),
src/app/(dashboard)/devices/[id]/actions.ts (Server Actions: approveDevice, rejectDevice, deleteDevice).
```

### 5.4 Claude Code Tasks — Reference Data & Users

```
Create brands, categories, and conditions management pages.
Each needs full CRUD with a modal form (shadcn Dialog) and inline delete confirmation.
Prevent deletion if records are referenced by existing devices.
```

```
Create the users management section: user list with search,
user detail page showing their devices, ratings, and account status.
```

**✅ Phase 5 complete when:** Admin can log in, see the dashboard metrics, approve a device submitted from the Flutter app, and manage brands/categories.

---

## Phase 6 — AI Agent & Elasticsearch

> Goal: Sellers can use the AI chat to create listings. Search returns real results.

### 6.1 Elasticsearch Setup

Option A — Local (development):
```bash
docker run -d --name elasticsearch \
  -p 9200:9200 \
  -e "discovery.type=single-node" \
  -e "xpack.security.enabled=false" \
  docker.elastic.co/elasticsearch/elasticsearch:8.13.0
```

Option B — Cloud: Use [Elastic Cloud](https://cloud.elastic.co) free trial.

Create the devices index:
```bash
curl -X PUT http://localhost:9200/devices \
  -H "Content-Type: application/json" \
  -d '{
    "mappings": {
      "properties": {
        "title": { "type": "text" },
        "description": { "type": "text" },
        "brand": { "type": "keyword" },
        "model": { "type": "text" },
        "price": { "type": "float" },
        "status": { "type": "keyword" },
        "condition": { "type": "keyword" },
        "specifications": {
          "properties": {
            "ram": { "type": "keyword" },
            "storage": { "type": "keyword" },
            "processor": { "type": "text" }
          }
        },
        "created_at": { "type": "date" }
      }
    }
  }'
```

Set up Supabase Database Webhook to call `POST /api/sync/devices` on device INSERT/UPDATE/DELETE:
- Go to Supabase Dashboard → Database → Webhooks
- Create webhook on `devices` table for INSERT, UPDATE, DELETE events
- URL: `https://your-api.com/api/sync/devices`
- Add header: `X-Sync-Secret: your-secret`

### 6.2 Claude Code Tasks — AI Agent Screen (mobile_app)

```
Create the AI Agent screen: features/ai_agent/presentation/screens/ai_device_screen.dart.
It should be a chat interface where the seller types responses to the AI.
When is_complete is true in the API response, auto-navigate to create_device_screen.dart
with all fields pre-filled from device_draft.
```

```
Add an image upload button to the AI Agent chat screen.
When seller uploads an image, encode it as base64 and include in the next API message.
```

**✅ Phase 6 complete when:** Seller completes the AI Agent flow and a pre-filled create device form appears. Approved devices appear in Elasticsearch search results.

---

## Phase 7 — Safe Trading Flow

> Goal: Full safe trading flow works end-to-end across Flutter app and admin dashboard.

### 7.1 Claude Code Tasks — mobile_app Safe Trading

```
Create the safe trading feature in mobile_app:
features/safe_trading/domain/models/safe_trading_model.dart,
features/safe_trading/data/safe_trading_repository.dart
(calls api_app POST /api/safe-trading/request),
features/safe_trading/presentation/screens/safe_trading_detail_screen.dart
showing the status timeline.
```

```
Add a 'Request Safe Trading' button to chat_screen.dart.
It should only appear for the buyer and only when no safe trading request exists yet.
On press, call the repository and show a confirmation dialog first.
```

```
Update chat_screen.dart to handle group chat mode fully:
- Show 'Safe Trading Active' banner when is_group_chat is true
- Show participant role badge (BUYER / SELLER / ADMIN) next to each message
- Show all three participant avatars in the chat header
```

### 7.2 Claude Code Tasks — admin_app Safe Trading

```
Create the safe trading management section in admin_app:
src/app/(dashboard)/safe-trading/page.tsx (list of all requests with status),
src/app/(dashboard)/safe-trading/[id]/page.tsx (detail with full timeline),
_components/group-chat-panel.tsx (real-time embedded chat using Supabase Realtime),
_components/verification-actions.tsx (buttons: accept, reject, verify payment,
verify delivery, complete, mark disputed),
src/app/(dashboard)/safe-trading/[id]/actions.ts (all Server Actions including
acceptSafeTradingRequest which adds admin to conversation_participants).
```

**✅ Phase 7 complete when:** Buyer requests safe trading → admin accepts from dashboard → admin joins the group chat → all three parties can send messages in the same conversation → admin verifies payment and delivery → request marked completed.

---

## Phase 8 — Payments & Push Notifications

> Goal: Stripe payment flow works. Users receive push notifications for key events.

### 8.1 Stripe Setup

1. Create account at https://stripe.com
2. Get test keys from Dashboard → Developers → API keys
3. Install Stripe CLI: `brew install stripe/stripe-cli/stripe`
4. Forward webhooks locally: `stripe listen --forward-to localhost:3000/api/payments/webhook`

### 8.2 Firebase Setup for Push Notifications

1. Create Firebase project at https://console.firebase.google.com
2. Add Android and iOS apps to the project
3. Download `google-services.json` → place in `mobile_app/android/app/`
4. Download `GoogleService-Info.plist` → place in `mobile_app/ios/Runner/`
5. Get service account credentials for `api_app`

### 8.3 Claude Code Tasks — Notifications (mobile_app)

```
Add firebase_messaging to mobile_app. On app startup, request notification
permission and save the FCM token to Supabase users table
(update fcm_token field via Supabase direct call).
Handle foreground notifications with a local banner.
```

### 8.4 Claude Code Tasks — Payments (mobile_app)

```
Add flutter_stripe to mobile_app. Create a PaymentScreen that:
1. Calls api_app to create a Stripe PaymentIntent
2. Presents the Stripe payment sheet
3. On success, the api_app Stripe webhook auto-updates the safe trading request status to payment_verified
```

**✅ Phase 8 complete when:** Payment completes via Stripe, safe trading status updates automatically via webhook, both buyer and seller receive a push notification.

---

## Phase 9 — Testing, Polish & Launch Prep

> Goal: All three apps are stable, secure, and ready for production deployment.

### 9.1 Testing Checklist

**api_app:**
```bash
bun test                    # All unit tests pass
bun run typecheck           # Zero TypeScript errors
```

Write tests for:
- `AiAgentService` — mock Anthropic SDK, verify system prompt is used
- `ContactGuard` — test all regex patterns including edge cases
- `SafeTradingService.acceptRequest` — verify all 3 DB operations are called
- `SearchService` — verify filter combinations produce correct ES queries

**mobile_app:**
```bash
fvm flutter test            # All unit tests pass
fvm flutter analyze         # Zero analyzer warnings
```

Write tests for:
- `ContactInfoGuard` utility (all patterns)
- `AuthRepository` (mock Supabase client)
- `DeviceRepository` (mock Supabase client)

**admin_app:**
```bash
npm run typecheck           # Zero TypeScript errors
npm run lint                # Zero lint errors
npm run build               # Build succeeds
```

### 9.2 Security Checklist

- [ ] `SUPABASE_SERVICE_ROLE_KEY` is only in `api_app` — never in Flutter or admin
- [ ] `ANTHROPIC_API_KEY` is only in `api_app`
- [ ] All `api_app` routes are protected with `authMiddleware` (except `/health` and `/api/payments/webhook`)
- [ ] All admin routes use both `authMiddleware` and `adminMiddleware`
- [ ] Contact info guard runs on both Flutter (client) and `api_app` (server)
- [ ] Stripe webhook signature is verified before processing
- [ ] RLS is enabled on all Supabase tables
- [ ] CORS in `api_app` only allows your admin dashboard domain + mobile app
- [ ] No secrets in git history — check with `git log --all -S "sk-ant"`

### 9.3 Performance Checklist

- [ ] Device images are compressed before upload (flutter_image_compress)
- [ ] Supabase queries use `.select()` with explicit columns — no `select *` in production
- [ ] Elasticsearch index has correct mappings (not auto-mapped)
- [ ] Redis rate limiting is active on all API routes
- [ ] Admin dashboard Server Components fetch data server-side (not client-side)
- [ ] `cached_network_image` is used for all device images in Flutter

### 9.4 Deployment

**api_app (Bun + Express):**
- Deploy to Railway, Render, or Fly.io
- Set all environment variables in the platform dashboard
- Point Supabase Database Webhook to the production URL

**admin_app (Next.js):**
- Deploy to Vercel (recommended for Next.js)
- Set `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`
- Add the Vercel domain to Supabase Auth → URL Configuration → Allowed redirect URLs

**mobile_app (Flutter):**
- Android: Generate keystore, build release APK/AAB, publish to Google Play
- iOS: Set up provisioning profiles in Xcode, archive and submit to App Store Connect

```bash
# Android release build
fvm flutter build appbundle --release

# iOS release build
fvm flutter build ipa --release
```

**✅ Phase 9 complete when:** All three apps are deployed, end-to-end flow works in production, zero TypeScript/Dart errors, security checklist is fully checked.

---

## Quick Reference — Claude Code Prompts Per App

### api_app

| Task | Prompt |
|---|---|
| Add a new endpoint | `Add POST /api/X endpoint with auth middleware, Zod validation schema, controller, and service following CLAUDE.md patterns` |
| Fix a type error | `Fix the TypeScript error in src/features/X/X.service.ts. Run bun run typecheck after.` |
| Add a test | `Write a bun test for SafeTradingService.acceptRequest. Mock the Supabase admin client.` |

### mobile_app

| Task | Prompt |
|---|---|
| Add a screen | `Create X screen in features/Y/presentation/screens/. Use Riverpod for state, GoRouter for navigation, following CLAUDE.md.` |
| Add a repository method | `Add getDeviceById(String id) to DeviceRepository. Return Either<Failure, DeviceModel>. Follow the error handling pattern in CLAUDE.md.` |
| Run code gen | `Run fvm flutter pub run build_runner build --delete-conflicting-outputs` |

### admin_app

| Task | Prompt |
|---|---|
| Add a page | `Create the /X page as a Server Component. Fetch data using createSupabaseServerClient(). Pass to a client component for interactivity. Follow CLAUDE.md.` |
| Add a Server Action | `Create a Server Action for X in app/(dashboard)/Y/actions.ts. Verify admin role first. Call revalidatePath after mutation. Follow CLAUDE.md.` |
| Add a shadcn component | `Run npx shadcn@latest add X, then use it in Y component` |

---

## Milestone Summary

| Milestone | What Works |
|---|---|
| M1 — Phase 1+2 done | API runs locally, all endpoints tested |
| M2 — Phase 3+4 done | Flutter app: auth, browse, list device, chat |
| M3 — Phase 5 done | Admin can approve/reject devices, manage data |
| M4 — Phase 6 done | AI Agent creates listings, search returns results |
| M5 — Phase 7 done | Safe trading full flow with group chat |
| M6 — Phase 8 done | Payments + push notifications working |
| M7 — Phase 9 done | All apps deployed and production-ready |
