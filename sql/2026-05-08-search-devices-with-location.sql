-- Extend public.search_devices RPC to accept country_id / state_id / city_id
-- filters and to return them on each hit, so the client can render the
-- location on each card and the search filter chip can roundtrip the value.
--
-- Idempotent — drops the previous signature first.
--
-- Applied via Supabase migrations:
--   search_devices_with_location

drop function if exists public.search_devices(
  text, uuid, uuid, uuid, text, numeric, numeric, text, text, text, text, integer, integer
);

create or replace function public.search_devices(
  search_query text default null::text,
  p_brand_id uuid default null::uuid,
  p_category_id uuid default null::uuid,
  p_condition_id uuid default null::uuid,
  p_status text default 'active'::text,
  p_min_price numeric default null::numeric,
  p_max_price numeric default null::numeric,
  p_ram text default null::text,
  p_storage text default null::text,
  p_processor text default null::text,
  p_sort text default 'relevance'::text,
  p_page integer default 1,
  p_limit integer default 20,
  p_country_id bigint default null::bigint,
  p_state_id   bigint default null::bigint,
  p_city_id    bigint default null::bigint
)
returns table(
  id uuid,
  title text,
  model text,
  price numeric,
  status text,
  warranty text,
  store_warranty_months integer,
  has_certificate boolean,
  specifications jsonb,
  features text[],
  created_at timestamp with time zone,
  seller_id uuid,
  brand_id uuid,
  category_id uuid,
  condition_id uuid,
  country_id bigint,
  state_id bigint,
  city_id bigint,
  primary_image_url text,
  seller_name text,
  seller_avatar_url text,
  seller_is_verified boolean,
  rank real,
  total_count bigint
)
language plpgsql
stable
as $function$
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
      d.country_id,
      d.state_id,
      d.city_id,
      (
        select di.url
        from public.device_images di
        where di.device_id = d.id
          and di.is_primary = true
        limit 1
      ) as primary_image_url,
      u.name as seller_name,
      u.avatar_url as seller_avatar_url,
      u.is_verified as seller_is_verified,
      case
        when v_tsquery is not null
          then ts_rank(d.search_vector, v_tsquery)
        else 0
      end as rank
    from public.devices d
    left join public.users u on u.id = d.seller_id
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
      and (p_country_id is null or d.country_id = p_country_id)
      and (p_state_id   is null or d.state_id   = p_state_id)
      and (p_city_id    is null or d.city_id    = p_city_id)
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
    b.country_id,
    b.state_id,
    b.city_id,
    b.primary_image_url,
    b.seller_name,
    b.seller_avatar_url,
    b.seller_is_verified,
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
$function$;
