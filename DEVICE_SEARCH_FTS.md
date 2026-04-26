# Device Search — PostgreSQL Full-Text Search (FTS) Setup

> Full-text search for the devices table using PostgreSQL `tsvector` + `tsquery`.
> Powered by Supabase. Zero extra infrastructure required.
> Redis caches results to avoid repeated DB hits.

---

## What This Covers

- Full-text search on `title`, `description`, `model`
- Exact filter on `brand`, `category`, `condition`, `status`
- Range filter on `price`
- Spec filters on `ram`, `storage`, `processor`
- Sort by `relevance`, `price_asc`, `price_desc`, `newest`
- Pagination (`page`, `limit`)
- Redis result caching (api_app)
- 'mobile_app' search implementation
- Admin dashboard search

---

## Step 1 — Add Search Vector Column

Run in **Supabase SQL Editor**:

```sql
-- Add generated tsvector column to devices table
-- This auto-updates whenever title, description, or model changes
alter table public.devices
  add column if not exists search_vector tsvector
  generated always as (
    to_tsvector('simple',
      coalesce(title,       '') || ' ' ||
      coalesce(description, '') || ' ' ||
      coalesce(model,       '')
    )
  ) stored;
```

---

## Step 2 — Create Search Index

```sql
-- GIN index for fast full-text search
create index if not exists devices_search_vector_idx
  on public.devices using gin(search_vector);

-- Supporting indexes for filter columns
create index if not exists devices_status_idx
  on public.devices(status);

create index if not exists devices_price_idx
  on public.devices(price);

create index if not exists devices_brand_idx
  on public.devices(brand_id);

create index if not exists devices_category_idx
  on public.devices(category_id);

create index if not exists devices_condition_idx
  on public.devices(condition_id);

create index if not exists devices_created_at_idx
  on public.devices(created_at desc);

-- Composite index for the most common filter combination
create index if not exists devices_status_price_idx
  on public.devices(status, price);
```

---

## Step 3 — Create Search Function

```sql
create or replace function public.search_devices(
  -- Full-text search
  search_query    text    default null,

  -- Filters
  p_brand_id      uuid    default null,
  p_category_id   uuid    default null,
  p_condition_id  uuid    default null,
  p_status        text    default 'active',
  p_min_price     numeric default null,
  p_max_price     numeric default null,

  -- Spec filters (stored in specifications jsonb)
  p_ram           text    default null,
  p_storage       text    default null,
  p_processor     text    default null,

  -- Sort
  p_sort          text    default 'relevance',  -- relevance | price_asc | price_desc | newest

  -- Pagination
  p_page          int     default 1,
  p_limit         int     default 20
)
returns table (
  id                  uuid,
  title               text,
  model               text,
  price               numeric,
  status              text,
  warranty            text,
  store_warranty_months int,
  has_certificate     boolean,
  specifications      jsonb,
  features            text[],
  created_at          timestamptz,
  seller_id           uuid,
  brand_id            uuid,
  category_id         uuid,
  condition_id        uuid,
  primary_image_url   text,
  rank                real,
  total_count         bigint
) as $$
declare
  v_offset    int  := (p_page - 1) * p_limit;
  v_tsquery   tsquery;
begin
  -- Build tsquery from search input (safe — handles empty/null)
  if search_query is not null and trim(search_query) <> '' then
    v_tsquery := plainto_tsquery('simple', search_query);
  end if;

  return query
  with base as (
    select
      d.id,
      d.title,
      d.model,
      d.price,
      d.status,
      d.warranty,
      d.store_warranty_months,
      d.has_certificate,
      d.specifications,
      d.features,
      d.created_at,
      d.seller_id,
      d.brand_id,
      d.category_id,
      d.condition_id,
      -- Primary image from device_images
      (
        select di.url
        from public.device_images di
        where di.device_id = d.id
          and di.is_primary = true
        limit 1
      ) as primary_image_url,
      -- Relevance rank (0 if no search query)
      case
        when v_tsquery is not null
        then ts_rank(d.search_vector, v_tsquery)
        else 0
      end as rank
    from public.devices d
    where
      -- Status filter
      d.status = p_status

      -- Full-text search (skip if no query)
      and (v_tsquery is null or d.search_vector @@ v_tsquery)

      -- Exact filters
      and (p_brand_id     is null or d.brand_id     = p_brand_id)
      and (p_category_id  is null or d.category_id  = p_category_id)
      and (p_condition_id is null or d.condition_id = p_condition_id)

      -- Price range
      and (p_min_price is null or d.price >= p_min_price)
      and (p_max_price is null or d.price <= p_max_price)

      -- Spec filters from jsonb
      and (p_ram       is null or d.specifications->>'ram'       ilike p_ram)
      and (p_storage   is null or d.specifications->>'storage'   ilike p_storage)
      and (p_processor is null or d.specifications->>'processor' ilike '%' || p_processor || '%')
  ),
  counted as (
    select count(*) as total from base
  )
  select
    b.id,
    b.title,
    b.model,
    b.price,
    b.status,
    b.warranty,
    b.store_warranty_months,
    b.has_certificate,
    b.specifications,
    b.features,
    b.created_at,
    b.seller_id,
    b.brand_id,
    b.category_id,
    b.condition_id,
    b.primary_image_url,
    b.rank,
    c.total as total_count
  from base b, counted c
  order by
    case when p_sort = 'price_asc'  then b.price end asc  nulls last,
    case when p_sort = 'price_desc' then b.price end desc nulls last,
    case when p_sort = 'newest'     then b.created_at end desc nulls last,
    case when p_sort = 'relevance' or p_sort is null
      then b.rank end desc nulls last,
    b.created_at desc  -- tiebreaker
  limit  p_limit
  offset v_offset;
end;
$$ language plpgsql stable;
```

---

## Step 4 — Verify the Function

```sql
-- Test: full-text search only
select id, title, price, rank, total_count
from search_devices(search_query => 'iPhone');

-- Test: filter by brand + price range
select id, title, price, rank, total_count
from search_devices(
  p_brand_id  => (select id from brands where slug = 'apple'),
  p_min_price => 10000,
  p_max_price => 50000
);

-- Test: search + condition filter + sort by price
select id, title, price, rank, total_count
from search_devices(
  search_query   => 'Samsung',
  p_condition_id => (select id from conditions where slug = 'like_new'),
  p_sort         => 'price_asc'
);

-- Test: spec filter
select id, title, price, specifications, total_count
from search_devices(
  p_ram     => '8GB',
  p_storage => '256GB',
  p_sort    => 'newest'
);

-- Test: pagination (page 2, 10 per page)
select id, title, price, total_count
from search_devices(
  search_query => 'phone',
  p_page       => 2,
  p_limit      => 10
);
```

---

## Step 5 — API Backend (api_app)

### Search Schema

```typescript
// features/search/search.schema.ts
import { z } from 'zod'

export const searchDevicesSchema = z.object({
  q:            z.string().max(200).optional(),
  brand_id:     z.string().uuid().optional(),
  category_id:  z.string().uuid().optional(),
  condition_id: z.string().uuid().optional(),
  status:       z.enum(['active', 'sold', 'pending']).default('active'),
  min_price:    z.coerce.number().positive().optional(),
  max_price:    z.coerce.number().positive().optional(),
  ram:          z.string().optional(),
  storage:      z.string().optional(),
  processor:    z.string().optional(),
  sort:         z.enum(['relevance', 'price_asc', 'price_desc', 'newest']).default('relevance'),
  page:         z.coerce.number().int().positive().default(1),
  limit:        z.coerce.number().int().min(1).max(50).default(20),
})

export type SearchDevicesQuery = z.infer<typeof searchDevicesSchema>
```

### Search Service

```typescript
// features/search/search.service.ts
import { redis } from '../../config/redis'
import { createSupabaseAdminClient } from '../../config/supabase'
import type { SearchDevicesQuery } from './search.schema'

const CACHE_TTL = 60 * 5  // 5 minutes

export class SearchService {
  async searchDevices(params: SearchDevicesQuery) {
    // Build a deterministic cache key from all params
    const cacheKey = `search:devices:${JSON.stringify(params)}`

    // Return cached result if available
    const cached = await redis.get(cacheKey)
    if (cached) return JSON.parse(cached)

    const supabase = createSupabaseAdminClient()

    const { data, error } = await supabase.rpc('search_devices', {
      search_query:   params.q            ?? null,
      p_brand_id:     params.brand_id     ?? null,
      p_category_id:  params.category_id  ?? null,
      p_condition_id: params.condition_id ?? null,
      p_status:       params.status,
      p_min_price:    params.min_price    ?? null,
      p_max_price:    params.max_price    ?? null,
      p_ram:          params.ram          ?? null,
      p_storage:      params.storage      ?? null,
      p_processor:    params.processor    ?? null,
      p_sort:         params.sort,
      p_page:         params.page,
      p_limit:        params.limit,
    })

    if (error) throw new AppError(error.message)

    const totalCount = data?.[0]?.total_count ?? 0

    const result = {
      data:  data ?? [],
      meta: {
        total:       Number(totalCount),
        page:        params.page,
        limit:       params.limit,
        total_pages: Math.ceil(Number(totalCount) / params.limit),
      },
    }

    // Cache result
    await redis.setex(cacheKey, CACHE_TTL, JSON.stringify(result))

    return result
  }

  // Call this whenever a device is created/updated/deleted
  // to prevent stale search results
  async invalidateDeviceCache() {
    const keys = await redis.keys('search:devices:*')
    if (keys.length > 0) await redis.del(...keys)
  }
}
```

### Search Router

```typescript
// features/search/search.router.ts
import { Router } from 'express'
import { asyncHandler } from '../../shared/utils/async-handler'
import { validate } from '../../middleware/validate.middleware'
import { SearchController } from './search.controller'
import { searchDevicesSchema } from './search.schema'

const controller = new SearchController()
export const searchRouter = Router()

// No auth required — public search
searchRouter.get(
  '/devices',
  validate(searchDevicesSchema, 'query'),  // validate query params not body
  asyncHandler(controller.searchDevices),
)
```

### Search Controller

```typescript
// features/search/search.controller.ts
import type { Request, Response } from 'express'
import { SearchService } from './search.service'

const service = new SearchService()

export class SearchController {
  searchDevices = async (req: Request, res: Response) => {
    const result = await service.searchDevices(req.query as any)
    res.json(result)
  }
}
```

### Invalidate Cache on Device Changes

```typescript
// In your device create/update/delete handlers — call this after any mutation
const searchService = new SearchService()
await searchService.invalidateDeviceCache()
```

### Update validate middleware to support query params

```typescript
// middleware/validate.middleware.ts
import type { Request, Response, NextFunction } from 'express'
import { type ZodSchema } from 'zod'

export const validate = (schema: ZodSchema, source: 'body' | 'query' = 'body') =>
  (req: Request, res: Response, next: NextFunction) => {
    if (source === 'query') {
      req.query = schema.parse(req.query)
    } else {
      req.body = schema.parse(req.body)
    }
    next()
  }
```

---

## Step 6 — 'mobile_app' Implementation

### Search Filter Model

```dart
// features/search/domain/models/device_filter_model.dart
class DeviceFilterModel {
  final String?  query;
  final String?  brandId;
  final String?  categoryId;
  final String?  conditionId;
  final String   status;
  final double?  minPrice;
  final double?  maxPrice;
  final String?  ram;
  final String?  storage;
  final String?  processor;
  final String   sort;           // relevance | price_asc | price_desc | newest
  final int      page;
  final int      limit;

  const DeviceFilterModel({
    this.query,
    this.brandId,
    this.categoryId,
    this.conditionId,
    this.status      = 'active',
    this.minPrice,
    this.maxPrice,
    this.ram,
    this.storage,
    this.processor,
    this.sort        = 'relevance',
    this.page        = 1,
    this.limit       = 20,
  });

  // Convert to query params for Dio
  Map<String, dynamic> toQueryParams() => {
    if (query        != null) 'q':            query,
    if (brandId      != null) 'brand_id':     brandId,
    if (categoryId   != null) 'category_id':  categoryId,
    if (conditionId  != null) 'condition_id': conditionId,
    'status':                                 status,
    if (minPrice     != null) 'min_price':    minPrice,
    if (maxPrice     != null) 'max_price':    maxPrice,
    if (ram          != null) 'ram':          ram,
    if (storage      != null) 'storage':      storage,
    if (processor    != null) 'processor':    processor,
    'sort':                                   sort,
    'page':                                   page,
    'limit':                                  limit,
  };

  DeviceFilterModel copyWith({
    String?  query,
    String?  brandId,
    String?  categoryId,
    String?  conditionId,
    String?  status,
    double?  minPrice,
    double?  maxPrice,
    String?  ram,
    String?  storage,
    String?  processor,
    String?  sort,
    int?     page,
    int?     limit,
  }) => DeviceFilterModel(
    query:        query        ?? this.query,
    brandId:      brandId      ?? this.brandId,
    categoryId:   categoryId   ?? this.categoryId,
    conditionId:  conditionId  ?? this.conditionId,
    status:       status       ?? this.status,
    minPrice:     minPrice     ?? this.minPrice,
    maxPrice:     maxPrice     ?? this.maxPrice,
    ram:          ram          ?? this.ram,
    storage:      storage      ?? this.storage,
    processor:    processor    ?? this.processor,
    sort:         sort         ?? this.sort,
    page:         page         ?? this.page,
    limit:        limit        ?? this.limit,
  );

  // Reset to default (clear all filters)
  DeviceFilterModel reset() => const DeviceFilterModel();
}
```

### Search Result Model

```dart
// features/search/domain/models/search_result_model.dart
class SearchResultModel {
  final List<DeviceModel> devices;
  final int               total;
  final int               page;
  final int               limit;
  final int               totalPages;

  const SearchResultModel({
    required this.devices,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>;
    return SearchResultModel(
      devices:    (json['data'] as List)
                    .map((e) => DeviceModel.fromJson(e))
                    .toList(),
      total:      meta['total']       as int,
      page:       meta['page']        as int,
      limit:      meta['limit']       as int,
      totalPages: meta['total_pages'] as int,
    );
  }
}
```

### Search Repository

```dart
// features/search/data/search_repository.dart
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

class SearchRepository {
  final Dio _dio;
  SearchRepository(this._dio);

  Future<Either<Failure, SearchResultModel>> searchDevices(
    DeviceFilterModel filter,
  ) async {
    try {
      final response = await _dio.get(
        '/api/search/devices',
        queryParameters: filter.toQueryParams(),
      );
      return Right(SearchResultModel.fromJson(response.data));
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Search failed'));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
```

### Search Provider

```dart
// features/search/domain/providers/search_provider.dart
@riverpod
SearchRepository searchRepository(SearchRepositoryRef ref) {
  return SearchRepository(ref.watch(dioProvider));
}

// Holds the current filter state
@riverpod
class SearchFilter extends _$SearchFilter {
  @override
  DeviceFilterModel build() => const DeviceFilterModel();

  void setQuery(String query) =>
    state = state.copyWith(query: query.isEmpty ? null : query, page: 1);

  void setBrand(String? brandId) =>
    state = state.copyWith(brandId: brandId, page: 1);

  void setCategory(String? categoryId) =>
    state = state.copyWith(categoryId: categoryId, page: 1);

  void setCondition(String? conditionId) =>
    state = state.copyWith(conditionId: conditionId, page: 1);

  void setPriceRange(double? min, double? max) =>
    state = state.copyWith(minPrice: min, maxPrice: max, page: 1);

  void setSort(String sort) =>
    state = state.copyWith(sort: sort, page: 1);

  void setRam(String? ram) =>
    state = state.copyWith(ram: ram, page: 1);

  void setStorage(String? storage) =>
    state = state.copyWith(storage: storage, page: 1);

  void nextPage() =>
    state = state.copyWith(page: state.page + 1);

  void reset() => state = const DeviceFilterModel();
}

// Executes the search whenever filter changes
@riverpod
Future<SearchResultModel> searchResults(SearchResultsRef ref) async {
  final filter     = ref.watch(searchFilterProvider);
  final repository = ref.watch(searchRepositoryProvider);

  final result = await repository.searchDevices(filter);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data)    => data,
  );
}
```

### Search Screen

```dart
// features/search/presentation/screens/search_screen.dart
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    // Wait 500ms after user stops typing before searching
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchFilterProvider.notifier).setQuery(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final filter  = ref.watch(searchFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller:  _searchController,
          onChanged:   _onSearchChanged,
          decoration:  const InputDecoration(
            hintText:  'Search devices...',
            border:    InputBorder.none,
          ),
        ),
        actions: [
          // Filter button
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Active filters chips
          _ActiveFilterChips(),

          // Sort bar
          _SortBar(),

          // Results
          Expanded(
            child: results.when(
              data: (data) => data.devices.isEmpty
                ? const Center(child: Text('No devices found'))
                : ListView.builder(
                    itemCount: data.devices.length + (data.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == data.devices.length) {
                        // Load more trigger
                        ref.read(searchFilterProvider.notifier).nextPage();
                        return const Center(child: CircularProgressIndicator());
                      }
                      return DeviceCard(device: data.devices[index]);
                    },
                  ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error:   (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context:     context,
      isScrollControlled: true,
      builder:     (_) => const SearchFilterSheet(),
    );
  }
}
```

### Filter Bottom Sheet

```dart
// features/search/presentation/widgets/search_filter_sheet.dart
class SearchFilterSheet extends ConsumerWidget {
  const SearchFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter     = ref.watch(searchFilterProvider);
    final brands     = ref.watch(brandsProvider);
    final categories = ref.watch(categoriesProvider);
    final conditions = ref.watch(conditionsProvider);

    return DraggableScrollableSheet(
      expand:          false,
      initialChildSize: 0.75,
      maxChildSize:    0.95,
      builder: (_, scrollController) => Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          controller: scrollController,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                TextButton(
                  onPressed: () => ref.read(searchFilterProvider.notifier).reset(),
                  child: const Text('Clear all'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category
            const Text('Category'),
            categories.when(
              data: (list) => Wrap(
                spacing: 8,
                children: list.map((cat) => FilterChip(
                  label:     Text(cat.name),
                  selected:  filter.categoryId == cat.id,
                  onSelected: (_) => ref
                    .read(searchFilterProvider.notifier)
                    .setCategory(filter.categoryId == cat.id ? null : cat.id),
                )).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error:   (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 16),

            // Condition
            const Text('Condition'),
            conditions.when(
              data: (list) => Wrap(
                spacing: 8,
                children: list.map((c) => FilterChip(
                  label:     Text(c.name),
                  selected:  filter.conditionId == c.id,
                  onSelected: (_) => ref
                    .read(searchFilterProvider.notifier)
                    .setCondition(filter.conditionId == c.id ? null : c.id),
                )).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error:   (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 16),

            // Price range
            const Text('Price Range'),
            _PriceRangeSlider(),
            const SizedBox(height: 16),

            // Brand
            const Text('Brand'),
            brands.when(
              data: (list) => Wrap(
                spacing: 8,
                children: list.map((b) => FilterChip(
                  label:     Text(b.name),
                  selected:  filter.brandId == b.id,
                  onSelected: (_) => ref
                    .read(searchFilterProvider.notifier)
                    .setBrand(filter.brandId == b.id ? null : b.id),
                )).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error:   (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 24),

            // Apply button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Show Results'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Step 7 — Admin Dashboard (admin_app)

The admin device list reuses the same `search_devices` RPC with all statuses.

```typescript
// app/(dashboard)/devices/page.tsx
import { createSupabaseServerClient } from '@/lib/supabase/server'

interface SearchParams {
  q?:           string
  brand_id?:    string
  category_id?: string
  status?:      string
  page?:        string
}

export default async function DevicesPage({
  searchParams,
}: {
  searchParams: SearchParams
}) {
  const supabase = await createSupabaseServerClient()

  const { data } = await supabase.rpc('search_devices', {
    search_query:  searchParams.q          ?? null,
    p_brand_id:    searchParams.brand_id   ?? null,
    p_category_id: searchParams.category_id ?? null,
    p_status:      searchParams.status     ?? 'pending',  // admin sees pending by default
    p_page:        parseInt(searchParams.page ?? '1'),
    p_limit:       25,
    p_sort:        'newest',
  })

  return <DeviceTable initialData={data ?? []} />
}
```

---

## Step 8 — Cache Invalidation Strategy

When should the search cache be cleared:

| Event | Action |
|---|---|
| Device created | `invalidateDeviceCache()` |
| Device updated | `invalidateDeviceCache()` |
| Device deleted | `invalidateDeviceCache()` |
| Device approved by admin | `invalidateDeviceCache()` |
| Device rejected by admin | `invalidateDeviceCache()` |

```typescript
// Add to your device service wherever mutations happen
import { searchService } from '../search/search.service'

// After any device mutation:
await searchService.invalidateDeviceCache()
```

---

## Step 9 — Upgrade Path to Typesense

When you're ready to scale beyond PostgreSQL FTS, the migration is straightforward:

1. Set up Typesense (self-hosted or Typesense Cloud)
2. Index all existing devices in one batch
3. Replace `search_devices` RPC calls in `search.service.ts` with Typesense client calls
4. Keep the same `SearchDevicesQuery` schema — no 'mobile_app' changes needed
5. Remove the `search_vector` column and its index from PostgreSQL

'mobile_app' never calls the search function directly — it always goes through `api_app`. So the upgrade is **purely a backend change** with zero mobile app updates required.

---

## Key Rules

| Rule | Detail |
|---|---|
| Always search via `api_app` | 'mobile_app' never calls `search_devices` RPC directly |
| Cache with Redis | 5-minute TTL on all search results |
| Invalidate on mutation | Clear cache after every device create/update/delete |
| Use `plainto_tsquery` | Safer than `to_tsquery` — handles user input without syntax errors |
| `ilike` for spec filters | Case-insensitive matching on RAM/storage values |
| Pagination via `page` + `limit` | Never use cursor-based pagination for filtered search |
| Debounce search input | 500ms delay in 'mobile_app' before firing the search request |
