import { redis } from '../../config/redis'
import { createSupabaseAdminClient } from '../../config/supabase'
import { AppError } from '../../shared/errors/app-error'
import type { SearchDevicesQuery } from './search.schema'

const CACHE_TTL = 60 * 5 // 5 minutes
const CACHE_PREFIX = 'search:devices'

interface SearchDeviceRow {
  id: string
  title: string
  model: string | null
  price: number
  status: string
  warranty: string | null
  store_warranty_months: number | null
  has_certificate: boolean | null
  specifications: Record<string, unknown> | null
  features: string[] | null
  created_at: string
  seller_id: string | null
  brand_id: string | null
  category_id: string | null
  condition_id: string | null
  country_id: number | null
  state_id: number | null
  city_id: number | null
  primary_image_url: string | null
  rank: number
  total_count: number | string
}

interface SearchResultPayload {
  data: Array<Omit<SearchDeviceRow, 'total_count'>>
  meta: {
    total: number
    page: number
    limit: number
    total_pages: number
  }
}

export class SearchService {
  async searchDevices(params: SearchDevicesQuery): Promise<SearchResultPayload> {
    const cacheKey = `${CACHE_PREFIX}:${JSON.stringify(params)}`

    const cached = await redis.get(cacheKey).catch(() => null)
    if (cached) {
      return JSON.parse(cached) as SearchResultPayload
    }

    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase.rpc('search_devices', {
      ...(params.q ? { search_query: params.q } : {}),
      ...(params.brand_id ? { p_brand_id: params.brand_id } : {}),
      ...(params.category_id ? { p_category_id: params.category_id } : {}),
      ...(params.condition_id ? { p_condition_id: params.condition_id } : {}),
      p_status: params.status,
      ...(params.min_price !== undefined
        ? { p_min_price: params.min_price }
        : {}),
      ...(params.max_price !== undefined
        ? { p_max_price: params.max_price }
        : {}),
      ...(params.ram ? { p_ram: params.ram } : {}),
      ...(params.storage ? { p_storage: params.storage } : {}),
      ...(params.processor ? { p_processor: params.processor } : {}),
      ...(params.country_id !== undefined
        ? { p_country_id: params.country_id }
        : {}),
      ...(params.state_id !== undefined
        ? { p_state_id: params.state_id }
        : {}),
      ...(params.city_id !== undefined
        ? { p_city_id: params.city_id }
        : {}),
      p_sort: params.sort,
      p_page: params.page,
      p_limit: params.limit,
    })

    if (error) throw new AppError(error.message)

    const rows = (data ?? []) as SearchDeviceRow[]
    const total = rows.length > 0 ? Number(rows[0]!.total_count) : 0

    const result: SearchResultPayload = {
      data: rows.map(({ total_count: _t, ...rest }) => rest),
      meta: {
        total,
        page: params.page,
        limit: params.limit,
        total_pages: Math.max(1, Math.ceil(total / params.limit)),
      },
    }

    await redis
      .setex(cacheKey, CACHE_TTL, JSON.stringify(result))
      .catch(() => undefined)

    return result
  }

  async invalidateDeviceCache(): Promise<void> {
    const pattern = `${CACHE_PREFIX}:*`
    const keys = await redis.keys(pattern).catch(() => [] as string[])
    if (keys.length > 0) await redis.del(...keys).catch(() => undefined)
  }
}

export const searchService = new SearchService()
