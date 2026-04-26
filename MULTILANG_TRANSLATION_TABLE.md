# Multi-Language Support — Translation Table Design

> Database design for Brands, Categories, and Conditions with full multi-language support.
> Pattern: **Translation Table** — base record + separate translation rows per language.
> **Supported languages: English (`en`) and Burmese (`my`)**

---

## Design Principles

- **`slug`** is the stable internal key your code always references — never translated, never changes
- **`name`** and other display fields live in translation tables only — never in the base table
- **Fallback** to English if a Burmese translation doesn't exist for a record
- **Adding a new language** = upsert new translation rows only — no schema changes required

---

## Schema Overview

```
languages
    └── code (PK)               'en', 'my'

categories
    └── id (PK)
    └── slug                    e.g. 'smartphone', 'tablet'
        └── category_translations
                └── (category_id, lang_code) UNIQUE
                └── name

brands
    └── id (PK)
    └── slug                    e.g. 'apple', 'samsung'
        └── brand_translations
                └── (brand_id, lang_code) UNIQUE
                └── name

conditions
    └── id (PK)
    └── slug                    e.g. 'new', 'like_new', 'good'
    └── sort
        └── condition_translations
                └── (condition_id, lang_code) UNIQUE
                └── name
                └── description
```

---

## Full SQL Migration

Run in **Supabase SQL Editor** in this exact order.

### Step 1 — Languages table

```sql
create table public.languages (
  code       text primary key,        -- ISO 639-1: 'en', 'my'
  name       text not null,           -- Display name: 'English', 'Burmese'
  is_default boolean default false,
  created_at timestamptz default now()
);

-- Only one language can be default
create unique index languages_default_idx
  on public.languages (is_default)
  where is_default = true;
```

### Step 2 — Categories

```sql
create table public.categories (
  id         uuid primary key default gen_random_uuid(),
  slug       text not null unique,    -- Internal key: 'smartphone', 'tablet'
  sort       int default 0,           -- Controls display order in UI
  created_at timestamptz default now()
);

create table public.category_translations (
  id          uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id) on delete cascade,
  lang_code   text not null references public.languages(code) on delete cascade,
  name        text not null,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now(),
  unique(category_id, lang_code)
);

create index category_translations_lang_idx
  on public.category_translations(lang_code);
```

### Step 3 — Brands

```sql
create table public.brands (
  id         uuid primary key default gen_random_uuid(),
  slug       text not null unique,    -- Internal key: 'apple', 'samsung'
  logo_url   text,
  sort       int default 0,           -- Controls display order in UI
  created_at timestamptz default now()
);

create table public.brand_translations (
  id         uuid primary key default gen_random_uuid(),
  brand_id   uuid not null references public.brands(id) on delete cascade,
  lang_code  text not null references public.languages(code) on delete cascade,
  name       text not null,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(brand_id, lang_code)
);

create index brand_translations_lang_idx
  on public.brand_translations(lang_code);
```

### Step 4 — Conditions

```sql
create table public.conditions (
  id         uuid primary key default gen_random_uuid(),
  slug       text not null unique,    -- Internal key: 'new', 'like_new', 'good'
  sort       int default 0,           -- Controls display order in UI
  created_at timestamptz default now()
);

create table public.condition_translations (
  id           uuid primary key default gen_random_uuid(),
  condition_id uuid not null references public.conditions(id) on delete cascade,
  lang_code    text not null references public.languages(code) on delete cascade,
  name         text not null,
  description  text,
  created_at   timestamptz default now(),
  updated_at   timestamptz default now(),
  unique(condition_id, lang_code)
);

create index condition_translations_lang_idx
  on public.condition_translations(lang_code);
```

---

## Data — UPSERT Queries

> All queries use `ON CONFLICT ... DO UPDATE` — safe to run multiple times.
> They **update** existing rows if already present, or insert if not.
> Run these after your schema migration and after your base records already exist in the database.

---

### Languages

```sql
insert into public.languages (code, name, is_default) values
  ('en', 'English', true),
  ('my', 'Burmese', false)
on conflict (code) do update set
  name       = excluded.name,
  is_default = excluded.is_default;
```

---

### Category Translations

```sql
-- Smartphone — EN
insert into public.category_translations (category_id, lang_code, name)
select id, 'en', 'Smartphone' from public.categories where slug = 'smartphone'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

-- Smartphone — MY
insert into public.category_translations (category_id, lang_code, name)
select id, 'my', 'စမတ်ဖုန်း' from public.categories where slug = 'smartphone'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

-- Tablet — EN
insert into public.category_translations (category_id, lang_code, name)
select id, 'en', 'Tablet' from public.categories where slug = 'tablet'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

-- Tablet — MY
insert into public.category_translations (category_id, lang_code, name)
select id, 'my', 'တက်ဘလက်' from public.categories where slug = 'tablet'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();
```

---

### Brand Translations

```sql
-- Apple
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Apple' from public.brands where slug = 'apple'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Apple' from public.brands where slug = 'apple'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Samsung
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Samsung' from public.brands where slug = 'samsung'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Samsung' from public.brands where slug = 'samsung'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Google
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Google' from public.brands where slug = 'google'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Google' from public.brands where slug = 'google'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Xiaomi
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Xiaomi' from public.brands where slug = 'xiaomi'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Xiaomi' from public.brands where slug = 'xiaomi'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- OPPO
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'OPPO' from public.brands where slug = 'oppo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'OPPO' from public.brands where slug = 'oppo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Vivo
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Vivo' from public.brands where slug = 'vivo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Vivo' from public.brands where slug = 'vivo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- OnePlus
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'OnePlus' from public.brands where slug = 'oneplus'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'OnePlus' from public.brands where slug = 'oneplus'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Huawei
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Huawei' from public.brands where slug = 'huawei'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Huawei' from public.brands where slug = 'huawei'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Realme
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Realme' from public.brands where slug = 'realme'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Realme' from public.brands where slug = 'realme'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Other
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Other' from public.brands where slug = 'other'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'အခြား' from public.brands where slug = 'other'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();
```

---

### Condition Translations

```sql
-- New — EN
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'New', 'Brand new, sealed in original packaging'
from public.conditions where slug = 'new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- New — MY
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'အသစ်', 'မူလထုပ်ပိုးမှုတွင် အသစ်ဖြစ်သည်'
from public.conditions where slug = 'new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Like New — EN
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Like New', 'Opened but barely used, no visible wear'
from public.conditions where slug = 'like_new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Like New — MY
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'အသစ်နှင့်တူ', 'ဖွင့်ထားသော်လည်း အသုံးနည်းသည်၊ မြင်ရသောပွန်းပဲ့မှုမရှိ'
from public.conditions where slug = 'like_new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Good — EN
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Good', 'Normal wear from regular use, fully functional'
from public.conditions where slug = 'good'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Good — MY
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'ကောင်းသည်', 'ပုံမှန်အသုံးပြုမှုမှ ပွန်းပဲ့မှုများ၊ အပြည့်အဝအလုပ်လုပ်သည်'
from public.conditions where slug = 'good'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Fair — EN
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Fair', 'Visible scratches or scuffs, works perfectly'
from public.conditions where slug = 'fair'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Fair — MY
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'သင့်တော်သည်', 'မြင်နိုင်သောဆေးကြောခြင်းများ၊ ကောင်းမွန်စွာအလုပ်လုပ်သည်'
from public.conditions where slug = 'fair'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Poor — EN
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Poor', 'Heavy wear or minor defects, functional'
from public.conditions where slug = 'poor'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Poor — MY
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'မကောင်း', 'ပြင်းထန်သောပွန်းပဲ့မှု သို့မဟုတ် အနည်းငယ်ချို့ယွင်းချက်များ၊ အလုပ်လုပ်သည်'
from public.conditions where slug = 'poor'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();
```

---

## Query Functions (with English fallback)

```sql
-- ─── CATEGORIES ───────────────────────────────────────────────────────────────
create or replace function public.get_categories(lang text default 'en')
returns table (id uuid, slug text, name text, lang_code text) as $$
  select
    c.id,
    c.slug,
    coalesce(t_lang.name, t_en.name) as name,
    lang                              as lang_code
  from public.categories c
  left join public.category_translations t_lang
    on t_lang.category_id = c.id and t_lang.lang_code = lang
  left join public.category_translations t_en
    on t_en.category_id = c.id and t_en.lang_code = 'en'
  order by coalesce(t_lang.name, t_en.name);
$$ language sql stable;

-- ─── BRANDS ───────────────────────────────────────────────────────────────────
create or replace function public.get_brands(lang text default 'en')
returns table (id uuid, slug text, name text, logo_url text, lang_code text) as $$
  select
    b.id,
    b.slug,
    coalesce(t_lang.name, t_en.name) as name,
    b.logo_url,
    lang                              as lang_code
  from public.brands b
  left join public.brand_translations t_lang
    on t_lang.brand_id = b.id and t_lang.lang_code = lang
  left join public.brand_translations t_en
    on t_en.brand_id = b.id and t_en.lang_code = 'en'
  order by coalesce(t_lang.name, t_en.name);
$$ language sql stable;

-- ─── CONDITIONS ───────────────────────────────────────────────────────────────
create or replace function public.get_conditions(lang text default 'en')
returns table (id uuid, slug text, name text, description text, sort int, lang_code text) as $$
  select
    c.id,
    c.slug,
    coalesce(t_lang.name,        t_en.name)        as name,
    coalesce(t_lang.description, t_en.description) as description,
    c.sort,
    lang                                            as lang_code
  from public.conditions c
  left join public.condition_translations t_lang
    on t_lang.condition_id = c.id and t_lang.lang_code = lang
  left join public.condition_translations t_en
    on t_en.condition_id = c.id and t_en.lang_code = 'en'
  order by c.sort;
$$ language sql stable;
```

### Verify output

```sql
select * from get_categories('my');
select * from get_brands('my');
select * from get_conditions('my');

select * from get_categories('en');
select * from get_brands('en');
select * from get_conditions('en');
select * from get_collections('en');
```

---

## Row Level Security (RLS)

```sql
alter table public.languages              enable row level security;
alter table public.categories             enable row level security;
alter table public.category_translations  enable row level security;
alter table public.brands                 enable row level security;
alter table public.brand_translations     enable row level security;
alter table public.conditions             enable row level security;
alter table public.condition_translations enable row level security;

-- Public read
create policy "Public read languages"             on public.languages             for select using (true);
create policy "Public read categories"            on public.categories            for select using (true);
create policy "Public read category_translations" on public.category_translations for select using (true);
create policy "Public read brands"                on public.brands                for select using (true);
create policy "Public read brand_translations"    on public.brand_translations    for select using (true);
create policy "Public read conditions"            on public.conditions            for select using (true);
create policy "Public read condition_translations"on public.condition_translations for select using (true);

-- Admin write only
create policy "Admin write languages"              on public.languages              for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');
create policy "Admin write categories"             on public.categories             for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');
create policy "Admin write category_translations"  on public.category_translations  for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');
create policy "Admin write brands"                 on public.brands                 for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');
create policy "Admin write brand_translations"     on public.brand_translations     for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');
create policy "Admin write conditions"             on public.conditions             for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');
create policy "Admin write condition_translations" on public.condition_translations  for all using (auth.jwt() -> 'app_metadata' ->> 'role' = 'admin');

```

---

## Flutter Implementation

### Supported Locales

```dart
// lib/core/constants/app_constants.dart
class SupportedLocales {
  static const en = Locale('en');
  static const my = Locale('my');
  static const all = [en, my];
  static const defaultLocale = en;
}
```

### Models

```dart
// lib/features/devices/domain/models/category_model.dart
class CategoryModel {
  final String id;
  final String slug;   // use for logic — language-independent
  final String name;   // use for display — translated

  const CategoryModel({required this.id, required this.slug, required this.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id:   json['id']   as String,
    slug: json['slug'] as String,
    name: json['name'] as String,
  );
}
// BrandModel — same + logoUrl
// ConditionModel — same + description, sortOrder
```

### Providers

```dart
// lib/features/devices/domain/providers/reference_provider.dart
@riverpod
Future<List<CategoryModel>> categories(CategoriesRef ref) async {
  final locale  = ref.watch(localeProvider);  // 'my' or 'en'
  final supabase = ref.watch(supabaseClientProvider);
  final response = await supabase
      .rpc('get_categories', params: {'lang': locale.languageCode});
  return (response as List).map((e) => CategoryModel.fromJson(e)).toList();
}

@riverpod
Future<List<BrandModel>> brands(BrandsRef ref) async {
  final locale  = ref.watch(localeProvider);
  final supabase = ref.watch(supabaseClientProvider);
  final response = await supabase
      .rpc('get_brands', params: {'lang': locale.languageCode});
  return (response as List).map((e) => BrandModel.fromJson(e)).toList();
}

@riverpod
Future<List<ConditionModel>> conditions(ConditionsRef ref) async {
  final locale  = ref.watch(localeProvider);
  final supabase = ref.watch(supabaseClientProvider);
  final response = await supabase
      .rpc('get_conditions', params: {'lang': locale.languageCode});
  return (response as List).map((e) => ConditionModel.fromJson(e)).toList();
}
```

### Dropdown Widget

```dart
final categories = ref.watch(categoriesProvider);

categories.when(
  data: (list) => DropdownButtonFormField<String>(
    items: list.map((cat) => DropdownMenuItem(
      value: cat.slug,       // ← store slug (stable, language-independent)
      child: Text(cat.name), // ← display translated name
    )).toList(),
    onChanged: (slug) => ref.read(filterProvider.notifier).setCategory(slug),
  ),
  loading: () => const CircularProgressIndicator(),
  error:   (e, _) => const Text('Error'),
);
```

---

## API Backend (api_app)

```typescript
// Allowed language codes — reject anything else
const SUPPORTED_LANGS = ['en', 'my'] as const
type LangCode = typeof SUPPORTED_LANGS[number]

function resolveLang(req: Request): LangCode {
  const raw = req.headers['accept-language']
    ?.split(',')[0]?.split('-')[0]?.trim() ?? 'en'
  return SUPPORTED_LANGS.includes(raw as LangCode) ? raw as LangCode : 'en'
}

// In search/reference service
async getCategories(lang: LangCode = 'en') {
  const { data, error } = await supabase.rpc('get_categories', { lang })
  if (error) throw new AppError(error.message)
  return data
}
```

---

## Admin Dashboard (admin_app)

### Update translation Server Action

```typescript
// app/(dashboard)/categories/actions.ts
'use server'

export async function updateCategoryTranslation(
  categoryId: string,
  langCode: 'en' | 'my',
  name: string,
) {
  const supabase = await createSupabaseServerClient()
  const { data: { user } } = await supabase.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') throw new Error('Unauthorized')

  await supabase
    .from('category_translations')
    .upsert(
      { category_id: categoryId, lang_code: langCode, name, updated_at: new Date().toISOString() },
      { onConflict: 'category_id,lang_code' }
    )

  revalidatePath('/categories')
}

// Same pattern for updateBrandTranslation and updateConditionTranslation
```

### Admin UI — Language tabs

```
┌─────────────────────────────────────────┐
│  Category: smartphone                   │
│  [EN] [MY]  ← language tabs            │
│                                         │
│  Name:  Smartphone              [Save]  │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  Condition: like_new   Sort: 2          │
│  [EN] [MY]  ← language tabs            │
│                                         │
│  Name:         Like New                 │
│  Description:  Opened but barely used   │
│                                 [Save]  │
└─────────────────────────────────────────┘
```

---

## Key Rules

| Rule | Detail |
|---|---|
| Always use `slug` in code | `'smartphone'`, `'like_new'` — never use translated name for logic |
| Always use `name` for display | Show translated name in all UI — never show slug to users |
| Only accept `en` or `my` | Reject or fall back any other lang code in the API |
| Fallback is automatic | SQL functions handle English fallback — no client-side logic needed |
| All writes use upsert | `on conflict ... do update` — safe to run queries multiple times |
| Admin writes via service role | Bypasses RLS — never expose service role key to client |
