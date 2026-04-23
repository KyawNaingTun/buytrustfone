# CLAUDE.md — Second-Hand Mobile Phone Marketplace (Flutter)

> This file is the source of truth for Claude Code when working on this project.
> Read it fully before making any changes to the codebase.

---

## Project Overview

A cross-platform mobile marketplace app for buying and selling second-hand smartphones and tablets. Built with Flutter (managed via FVM) and Supabase as the primary backend. An AI Agent (Claude API) assists sellers through a conversational device creation interface.

**Platforms:** Android, iOS (primary).

> **Admin Dashboard** is a separate Next.js project. See `admin-dashboard/CLAUDE.md` for its architecture and conventions.
>
> **API Backend** is a separate Bun + Express project. See `api-backend/CLAUDE.md` for its architecture and conventions.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile framework | Flutter (via FVM) |
| State management | Riverpod |
| Navigation | GoRouter |
| Backend / DB | Supabase (PostgreSQL + pgvector + Realtime + Storage) |
| Search | Elasticsearch (or Typesense) — synced from Supabase |
| Cache / Rate limit | Redis (Upstash) |
| AI Agent | Anthropic Claude API (`claude-sonnet-4-20250514`) |
| Image storage | Supabase Storage (S3-compatible) |
| Payments | (TBD — Stripe or Omise) |
| HTTP client | Dio (for custom backend calls) |
| Local storage | flutter_secure_storage, shared_preferences |

---

## Flutter Version

This project uses **FVM** (Flutter Version Management).

```bash
# Always run Flutter commands via FVM
fvm flutter run
fvm flutter pub get
fvm flutter pub add <package>
fvm flutter build apk
fvm flutter test
```

Never run bare `flutter` commands. Always prefix with `fvm`.

---

## Project Structure

```
lib/
├── main.dart
├── app.dart                        # App root, GoRouter setup, ProviderScope
├── core/
│   ├── constants/
│   │   ├── app_constants.dart      # API URLs, keys, timeouts
│   │   └── supabase_constants.dart # Table names, bucket names, RPC names
│   ├── errors/
│   │   ├── app_exception.dart
│   │   └── failure.dart
│   ├── extensions/                 # Dart extensions (String, DateTime, etc.)
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_text_styles.dart
│   └── utils/
│       ├── validators.dart
│       └── contact_info_guard.dart # Regex to detect phone/email/address in chat
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository.dart
│   │   │   └── auth_remote_data_source.dart
│   │   ├── domain/
│   │   │   ├── models/user_model.dart
│   │   │   └── providers/auth_provider.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── login_screen.dart
│   │       │   ├── register_screen.dart
│   │       │   └── forgot_password_screen.dart
│   │       └── widgets/
│   ├── profile/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── devices/
│   │   ├── data/
│   │   │   ├── device_repository.dart
│   │   │   └── device_remote_data_source.dart
│   │   ├── domain/
│   │   │   ├── models/
│   │   │   │   ├── device_model.dart
│   │   │   │   ├── device_specs_model.dart
│   │   │   │   └── device_filter_model.dart
│   │   │   └── providers/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── devices_feed_screen.dart
│   │       │   ├── device_detail_screen.dart
│   │       │   ├── create_device_screen.dart
│   │       │   └── my_devices_screen.dart
│   │       └── widgets/
│   ├── search/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── chat/
│   │   ├── data/
│   │   │   ├── chat_repository.dart
│   │   │   └── chat_realtime_source.dart
│   │   ├── domain/
│   │   │   ├── models/message_model.dart
│   │   │   └── providers/chat_provider.dart
│   │   └── presentation/
│   │       ├── screens/chat_screen.dart
│   │       └── widgets/
│   ├── ai_agent/
│   │   ├── data/
│   │   │   └── ai_agent_repository.dart    # Calls your backend → Claude API
│   │   ├── domain/
│   │   └── presentation/
│   │       └── screens/ai_device_screen.dart
│   ├── ratings/
│   └── safe_trading/
├── shared/
│   ├── widgets/                    # Reusable UI components
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── device_card.dart
│   │   ├── loading_overlay.dart
│   │   ├── error_widget.dart
│   │   └── image_picker_widget.dart
│   └── providers/
│       └── supabase_provider.dart  # Global SupabaseClient provider
└── l10n/                           # Localization (if needed)
```

---

## Supabase Setup

### Initialization

```dart
// main.dart
await Supabase.initialize(
  url: AppConstants.supabaseUrl,
  anonKey: AppConstants.supabaseAnonKey,
);
```

Always use `Supabase.instance.client` via a Riverpod provider — never access it directly in widgets.

```dart
// shared/providers/supabase_provider.dart
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
```

### Table Reference Constants

```dart
// core/constants/supabase_constants.dart
class SupabaseTables {
  static const users = 'users';
  static const devices = 'devices';
  static const deviceImages = 'device_images';
  static const deviceSpecs = 'device_specs';
  static const messages = 'messages';
  static const conversations = 'conversations';
  static const ratings = 'ratings';
  static const brands = 'brands';
  static const categories = 'categories';
  static const conditions = 'conditions';
  static const safeTradingRequests = 'safe_trading_requests';
  static const conversationParticipants = 'conversation_participants';
}

class SupabaseBuckets {
  static const deviceImages = 'device-images';
  static const avatars = 'avatars';
  static const certificates = 'certificates';
}
```

---

## Database Schema (PostgreSQL via Supabase)

### Core Tables

```sql
-- users (extends Supabase auth.users)
create table public.users (
  id uuid references auth.users(id) primary key,
  name text,
  avatar_url text,
  phone text,
  city text,
  state text,
  country text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- brands
create table public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  logo_url text,
  created_at timestamptz default now()
);

-- categories
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique  -- e.g. Smartphone, Tablet
);

-- conditions
create table public.conditions (
  id uuid primary key default gen_random_uuid(),
  name text not null unique  -- e.g. New, Like New, Good, Fair, Poor
);

-- devices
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
  status text default 'pending',      -- pending, active, sold, rejected
  warranty text default 'none',       -- none, 1_month, 3_months, 6_months, 12_months
  store_warranty_months int default 0,
  has_certificate boolean default false,
  certificate_url text,
  specifications jsonb,               -- { ram, storage, battery, camera, display, processor }
  features text[],
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- device_images
create table public.device_images (
  id uuid primary key default gen_random_uuid(),
  device_id uuid references public.devices(id) on delete cascade,
  url text not null,
  is_primary boolean default false,
  sort_order int default 0
);

-- conversations
create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  device_id uuid references public.devices(id),
  buyer_id uuid references public.users(id),
  seller_id uuid references public.users(id),
  created_at timestamptz default now()
);

-- messages
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id) on delete cascade,
  sender_id uuid references public.users(id),
  content text not null,
  is_flagged boolean default false,  -- set true if contact info detected
  created_at timestamptz default now()
);

-- ratings
create table public.ratings (
  id uuid primary key default gen_random_uuid(),
  rater_id uuid references public.users(id),
  ratee_id uuid references public.users(id),
  device_id uuid references public.devices(id),
  score int check (score between 1 and 5),
  comment text,
  created_at timestamptz default now()
);

-- conversation_participants (for group chat support)
-- Tracks all members of a conversation: buyer, seller, and admin (when safe trading is accepted)
create table public.conversation_participants (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id) on delete cascade,
  user_id uuid references public.users(id) on delete cascade,
  role text not null,              -- buyer | seller | admin
  joined_at timestamptz default now(),
  unique(conversation_id, user_id)
);

-- safe_trading_requests
create table public.safe_trading_requests (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id),
  buyer_id uuid references public.users(id),
  seller_id uuid references public.users(id),
  admin_id uuid references public.users(id),   -- assigned when request is accepted
  status text default 'pending',  -- pending, accepted, payment_verified, delivery_verified, completed, disputed
  payment_verified_at timestamptz,
  delivery_verified_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz default now()
);
```

---

## State Management — Riverpod

Use **Riverpod** with code generation (`riverpod_generator`).

### Rules

- Use `@riverpod` annotation for all providers
- Use `AsyncNotifier` for providers that load data
- Use `Notifier` for synchronous state
- Never use `StateProvider` for complex state
- Keep providers in `domain/providers/` inside each feature folder
- Use `ref.invalidate()` to refresh data after mutations

### Pattern: Repository + Provider

```dart
// data/device_repository.dart
class DeviceRepository {
  final SupabaseClient _client;
  DeviceRepository(this._client);

  Future<List<DeviceModel>> getActiveDevices() async {
    final response = await _client
        .from(SupabaseTables.devices)
        .select('*, brands(*), categories(*), conditions(*), device_images(*)')
        .eq('status', 'active')
        .order('created_at', ascending: false);
    return response.map((e) => DeviceModel.fromJson(e)).toList();
  }
}

// domain/providers/device_provider.dart
@riverpod
DeviceRepository deviceRepository(DeviceRepositoryRef ref) {
  return DeviceRepository(ref.watch(supabaseClientProvider));
}

@riverpod
Future<List<DeviceModel>> activeDevices(ActiveDevicesRef ref) async {
  return ref.watch(deviceRepositoryProvider).getActiveDevices();
}
```

---

## Navigation — GoRouter

Define all routes in `app.dart` or a dedicated `router.dart`.

```dart
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  return GoRouter(
    initialLocation: '/devices',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.fullPath?.startsWith('/auth') ?? false;
      if (!isLoggedIn && !isAuthRoute) return '/auth/login';
      if (isLoggedIn && isAuthRoute) return '/devices';
      return null;
    },
    routes: [
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/devices', builder: (_, __) => const DevicesFeedScreen()),
      GoRoute(
        path: '/devices/:id',
        builder: (_, state) => DeviceDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/devices/create', builder: (_, __) => const CreateDeviceScreen()),
      GoRoute(
        path: '/chat/:conversationId',
        builder: (_, state) => ChatScreen(conversationId: state.pathParameters['conversationId']!),
      ),
      GoRoute(
        path: '/safe-trading',
        builder: (_, __) => const SafeTradingListScreen(),
      ),
      GoRoute(
        path: '/safe-trading/:id',
        builder: (_, state) => SafeTradingDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/ai-agent', builder: (_, __) => const AiDeviceScreen()),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
    ],
  );
});
```

---

## Authentication

Supported providers via Supabase Auth:

- **Email + Password**
- **Google OAuth** (use `google_sign_in` package)
- **Facebook OAuth** (use `flutter_facebook_auth` package)
- **Phone OTP** (Supabase built-in)

### Auth State Provider

```dart
@riverpod
Stream<AuthState> authState(AuthStateRef ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
}

@riverpod
User? currentUser(CurrentUserRef ref) {
  return ref.watch(authStateProvider).valueOrNull?.session?.user;
}
```

### Deep Link Handling (for OAuth on mobile)

Configure your app scheme in `AndroidManifest.xml` and `Info.plist`. Use `app_links` package to handle the Supabase OAuth callback redirect.

---

## Device Model

```dart
// features/devices/domain/models/device_model.dart
class DeviceModel {
  final String id;
  final String sellerId;
  final String title;
  final BrandModel? brand;
  final String? model;
  final int? year;
  final String? description;
  final double price;
  final CategoryModel? category;
  final ConditionModel? condition;
  final String status; // pending | active | sold | rejected
  final String warranty; // none | 1_month | 3_months | 6_months | 12_months
  final int storeWarrantyMonths;
  final bool hasCertificate;
  final String? certificateUrl;
  final DeviceSpecsModel? specifications;
  final List<String> features;
  final List<DeviceImageModel> images;
  final DateTime createdAt;
  final DateTime updatedAt;

  // fromJson / toJson — use json_serializable
}

class DeviceSpecsModel {
  final String? ram;        // e.g. "8GB"
  final String? storage;    // e.g. "256GB"
  final String? battery;    // e.g. "5000mAh"
  final String? camera;     // e.g. "108MP + 12MP"
  final String? display;    // e.g. "6.7\" AMOLED 120Hz"
  final String? processor;  // e.g. "Snapdragon 8 Gen 2"
}
```

---

## Real-time Chat

Use Supabase Realtime to subscribe to the `messages` table.

```dart
// features/chat/data/chat_realtime_source.dart
class ChatRealtimeSource {
  final SupabaseClient _client;
  ChatRealtimeSource(this._client);

  Stream<MessageModel> messagesStream(String conversationId) {
    return _client
        .from(SupabaseTables.messages)
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at')
        .map((rows) => rows.map(MessageModel.fromJson).last);
  }

  Future<void> sendMessage({
    required String conversationId,
    required String content,
    required String senderId,
  }) async {
    // Run contact-info guard BEFORE inserting
    if (ContactInfoGuard.hasContactInfo(content)) {
      throw AppException('Sharing contact information is not allowed in chat.');
    }
    await _client.from(SupabaseTables.messages).insert({
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
    });
  }
}
```

### Contact Info Guard

```dart
// core/utils/contact_info_guard.dart
class ContactInfoGuard {
  static final _phoneRegex = RegExp(
    r'(\+?[\d\s\-\(\)]{9,15})',
  );
  static final _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
  );
  static final _lineIdRegex = RegExp(r'\bline\s*id\s*[:\-]?\s*\S+', caseSensitive: false);
  static final _telegramRegex = RegExp(r'\bt\.me\/\S+|\btelegram\s*[:\-]?\s*\S+', caseSensitive: false);

  static bool hasContactInfo(String message) {
    return _phoneRegex.hasMatch(message) ||
        _emailRegex.hasMatch(message) ||
        _lineIdRegex.hasMatch(message) ||
        _telegramRegex.hasMatch(message);
  }

  static String redact(String message) {
    return message
        .replaceAll(_phoneRegex, '[phone removed]')
        .replaceAll(_emailRegex, '[email removed]')
        .replaceAll(_lineIdRegex, '[Line ID removed]')
        .replaceAll(_telegramRegex, '[Telegram removed]');
  }
}
```

---

## AI Agent (Claude API)

The AI Agent helps sellers create device listings conversationally. **Never call the Claude API directly from Flutter** — all Claude API calls go through your dedicated backend.

### Flow

```
Flutter AI Chat Screen
    → POST /ai-agent/message (your backend)
        → Claude API (claude-sonnet-4-20250514)
        → Returns structured device data or follow-up question
    → Flutter renders response
    → On completion → auto-fills CreateDeviceScreen form
```

### Backend Endpoint Contract

```dart
// features/ai_agent/data/ai_agent_repository.dart
class AiAgentRepository {
  final Dio _dio;
  AiAgentRepository(this._dio);

  Future<AiAgentResponse> sendMessage({
    required String sessionId,
    required String message,
    String? imageBase64,
    List<Map<String, dynamic>>? conversationHistory,
  }) async {
    final response = await _dio.post('/ai-agent/message', data: {
      'session_id': sessionId,
      'message': message,
      if (imageBase64 != null) 'image': imageBase64,
      'history': conversationHistory ?? [],
    });
    return AiAgentResponse.fromJson(response.data);
  }
}

class AiAgentResponse {
  final String reply;                   // Text response to show user
  final DeviceDraftModel? deviceDraft; // Populated when agent has enough info
  final bool isComplete;               // True when ready to create device
}
```

---

## Search

Device search queries go to Elasticsearch (or Typesense) via your backend. Do NOT query Supabase directly for search.

### Supported Filters

```dart
class DeviceFilterModel {
  final String? query;          // Full-text search
  final String? brandId;
  final String? categoryId;
  final String? conditionId;
  final String? status;
  final double? minPrice;
  final double? maxPrice;
  final String? ram;
  final String? storage;
  final String? processor;
  final String sortBy;          // 'price_asc' | 'price_desc' | 'newest' | 'relevance'
  final int page;
  final int pageSize;
}
```

---

## Image Handling

Upload images to Supabase Storage. Always compress before uploading.

```dart
// Example: upload device image
Future<String> uploadDeviceImage(File imageFile, String deviceId) async {
  final compressed = await FlutterImageCompress.compressAndGetFile(
    imageFile.path,
    '${imageFile.path}_compressed.jpg',
    quality: 80,
    minWidth: 1080,
    minHeight: 1080,
  );

  final fileName = '${deviceId}/${DateTime.now().millisecondsSinceEpoch}.jpg';
  await supabase.storage
      .from(SupabaseBuckets.deviceImages)
      .upload(fileName, File(compressed!.path));

  return supabase.storage
      .from(SupabaseBuckets.deviceImages)
      .getPublicUrl(fileName);
}
```

**Packages:** `image_picker`, `flutter_image_compress`

---

## Safe Trading Flow

Safe trading is a buyer-initiated protection mode within a chat conversation. When accepted by admin, the conversation upgrades to a **group chat** including the buyer, seller, and admin.

### States

```
pending → accepted → payment_verified → delivery_verified → completed
                                                           → disputed
```

### Group Chat Upgrade on Acceptance

When an admin accepts a safe trading request:
1. Admin is added to `conversation_participants` with `role = 'admin'`
2. The existing buyer–seller conversation becomes a 3-way group chat
3. All three parties (buyer, seller, admin) receive real-time messages in the same `conversation_id`
4. The Flutter `ChatScreen` detects `is_group_chat` and renders participant avatars + role badges

### Conversation Schema

```
conversations
  ├── buyer_id          (original 1-on-1 participant)
  ├── seller_id         (original 1-on-1 participant)
  └── is_group_chat     boolean — true once admin joins

conversation_participants   (authoritative membership list)
  ├── role = 'buyer'
  ├── role = 'seller'
  └── role = 'admin'    (added when safe trading request is accepted)
```

### Rules

- Only the buyer can initiate a safe trading request
- Admin accepts/rejects from the admin dashboard; on acceptance they are auto-joined to the conversation
- Once admin joins, all messages are visible to buyer, seller, and admin simultaneously
- Contact-info guard still applies to ALL participants including admin
- Payment verification and delivery verification are handled server-side (never trust client)
- All state changes are logged with timestamps
- Admin joining does NOT create a new conversation — same `conversation_id` is reused

### Updated `conversations` Table

```sql
alter table public.conversations
  add column is_group_chat boolean default false;
```

### ChatScreen Behaviour

```dart
// When is_group_chat is true, ChatScreen shows:
// - Group header with participant avatars (buyer, seller, admin)
// - Role badge next to each message sender name
// - "Safe Trading Active" banner at the top
// - Admin messages styled differently (e.g. distinct bubble colour)
```

### RLS for Group Chat Messages

```sql
-- Participants (including admin) can read messages in their conversations
create policy "Participants can read group messages"
on public.messages for select
using (
  exists (
    select 1 from public.conversation_participants cp
    where cp.conversation_id = messages.conversation_id
      and cp.user_id = auth.uid()
  )
);

-- Participants can send messages
create policy "Participants can send messages"
on public.messages for insert
with check (
  sender_id = auth.uid() and
  exists (
    select 1 from public.conversation_participants cp
    where cp.conversation_id = messages.conversation_id
      and cp.user_id = auth.uid()
  )
);
```

---

## Error Handling

Use a sealed `Failure` class and always catch Supabase exceptions:

```dart
// In repositories — always wrap Supabase calls
try {
  final result = await _client.from('devices').select();
  return Right(result.map(DeviceModel.fromJson).toList());
} on PostgrestException catch (e) {
  return Left(DatabaseFailure(e.message));
} on StorageException catch (e) {
  return Left(StorageFailure(e.message));
} catch (e) {
  return Left(UnknownFailure(e.toString()));
}
```

Use `Either<Failure, T>` from `fpdart` for repository return types.

---

## Key Packages

```yaml
dependencies:
  # Supabase
  supabase_flutter: ^2.x.x

  # State management & navigation
  flutter_riverpod: ^2.x.x
  riverpod_annotation: ^2.x.x
  go_router: ^14.x.x

  # Auth
  google_sign_in: ^6.x.x
  flutter_facebook_auth: ^7.x.x

  # Networking
  dio: ^5.x.x

  # Models
  freezed_annotation: ^2.x.x
  json_annotation: ^4.x.x

  # Images
  image_picker: ^1.x.x
  flutter_image_compress: ^2.x.x
  cached_network_image: ^3.x.x

  # Storage
  flutter_secure_storage: ^9.x.x
  shared_preferences: ^2.x.x

  # Utilities
  fpdart: ^1.x.x            # Either type for error handling
  app_links: ^6.x.x         # Deep linking for OAuth
  intl: ^0.19.x             # Formatting
  uuid: ^4.x.x

dev_dependencies:
  riverpod_generator: ^2.x.x
  build_runner: ^2.x.x
  freezed: ^2.x.x
  json_serializable: ^6.x.x
```

---

## Code Generation

Run after adding/modifying annotated files:

```bash
fvm flutter pub run build_runner build --delete-conflicting-outputs
```

Or in watch mode during development:

```bash
fvm flutter pub run build_runner watch --delete-conflicting-outputs
```

---

## Environment Variables

Never hardcode keys. Use a `.env` file with `flutter_dotenv` or compile-time `--dart-define`:

```bash
fvm flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ... \
  --dart-define=BACKEND_URL=https://api.yourapp.com
```

Access in code:

```dart
class AppConstants {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const backendUrl = String.fromEnvironment('BACKEND_URL');
}
```

---

## Row Level Security (RLS) Policies — Key Rules

These are enforced at the database level. Do not re-implement them in Flutter.

| Table | Read | Write |
|---|---|---|
| devices (active) | Anyone | Owner only |
| devices (pending/rejected) | Owner only | Owner only |
| messages | Conversation participants only | Sender only |
| users (profile) | Anyone | Self only |
| safe_trading_requests | Buyer + Seller + Admin | Backend only |
| conversation_participants | Conversation members only | Backend only |
| brands / categories | Anyone | Read only (mutations via admin dashboard) |

> Admin RLS policies are defined in the admin dashboard project (`admin-dashboard/CLAUDE.md`).

---

## Coding Conventions

- Use `const` constructors wherever possible
- Prefer `final` over `var`
- One widget per file; file name matches class name in snake_case
- No business logic in widgets — use Riverpod providers
- All strings that face the user go through `l10n` (or constants) — no hardcoded user-facing strings in widgets
- Use `debugPrint` not `print`; remove all debug prints before committing
- Format with `fvm flutter format .` before committing

---

## Testing

```bash
# Unit tests
fvm flutter test

# Integration tests
fvm flutter test integration_test/

# Single test file
fvm flutter test test/features/devices/device_repository_test.dart
```

- Unit test all repository methods using `mocktail`
- Unit test the `ContactInfoGuard` utility thoroughly
- Integration test auth flows end-to-end

---

## Git Conventions

- Branch naming: `feature/<name>`, `fix/<name>`, `chore/<name>`
- Commit format: `feat: add device detail screen`, `fix: chat message not updating`
- Never commit `.env`, `*.g.dart` (generated), or `*.freezed.dart`

---

## What Requires the Dedicated Backend (Not Supabase Direct)

| Feature | Reason |
|---|---|
| AI Agent messages | Anthropic API key must stay server-side |
| Contact-info scanning | Secondary server-side enforcement (client is first layer) |
| Payment webhooks | Stripe/Omise webhooks need a server endpoint |
| Safe trading state transitions | Requires server-side validation and audit logging |
| Admin joining group chat | Backend adds admin to conversation_participants on acceptance |
| Elasticsearch sync | Triggered by Postgres → backend → search index |
| Push notifications | FCM server key is a secret |

All backend calls go through the `Dio` client. Base URL is `AppConstants.backendUrl`. Include the Supabase JWT in the `Authorization: Bearer <token>` header for all backend requests so the backend can verify the caller's identity.

```dart
_dio.options.headers['Authorization'] =
    'Bearer ${Supabase.instance.client.auth.currentSession?.accessToken}';
```
