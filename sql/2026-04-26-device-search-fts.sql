-- Device Search — PostgreSQL Full-Text Search (FTS) Setup
-- Generates a tsvector column on devices, supporting indexes, and a search_devices() RPC.

-- Step 1: search_vector column
alter table public.devices
  add column if not exists search_vector tsvector
  generated always as (
    to_tsvector('simple',
      coalesce(title,       '') || ' ' ||
      coalesce(description, '') || ' ' ||
      coalesce(model,       '')
    )
  ) stored;

-- Step 2: indexes
create index if not exists devices_search_vector_idx
  on public.devices using gin(search_vector);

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

create index if not exists devices_status_price_idx
  on public.devices(status, price);

-- Step 3: search_devices RPC
create or replace function public.search_devices(
  search_query    text    default null,
  p_brand_id      uuid    default null,
  p_category_id   uuid    default null,
  p_condition_id  uuid    default null,
  p_status        text    default 'active',
  p_min_price     numeric default null,
  p_max_price     numeric default null,
  p_ram           text    default null,
  p_storage       text    default null,
  p_processor     text    default null,
  p_sort          text    default 'relevance',
  p_page          int     default 1,
  p_limit         int     default 20
)
returns table (
  id                    uuid,
  title                 text,
  model                 text,
  price                 numeric,
  status                text,
  warranty              text,
  store_warranty_months int,
  has_certificate       boolean,
  specifications        jsonb,
  features              text[],
  created_at            timestamptz,
  seller_id             uuid,
  brand_id              uuid,
  category_id           uuid,
  condition_id          uuid,
  primary_image_url     text,
  rank                  real,
  total_count           bigint
) as $$
declare
  v_offset  int := (p_page - 1) * p_limit;
  v_tsquery tsquery;
begin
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
      (
        select di.url
        from public.device_images di
        where di.device_id = d.id
          and di.is_primary = true
        limit 1
      ) as primary_image_url,
      case
        when v_tsquery is not null
          then ts_rank(d.search_vector, v_tsquery)
        else 0
      end as rank
    from public.devices d
    where
      d.status = p_status
      and (v_tsquery is null or d.search_vector @@ v_tsquery)
      and (p_brand_id     is null or d.brand_id     = p_brand_id)
      and (p_category_id  is null or d.category_id  = p_category_id)
      and (p_condition_id is null or d.condition_id = p_condition_id)
      and (p_min_price is null or d.price >= p_min_price)
      and (p_max_price is null or d.price <= p_max_price)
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
    b.created_at desc
  limit  p_limit
  offset v_offset;
end;
$$ language plpgsql stable;

grant execute on function public.search_devices(
  text, uuid, uuid, uuid, text, numeric, numeric, text, text, text, text, int, int
) to anon, authenticated, service_role;
