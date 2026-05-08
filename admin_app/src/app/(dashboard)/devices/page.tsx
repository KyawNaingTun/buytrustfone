import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { pickName } from '@/lib/i18n/pick-translation'
import type { DeviceListItem, DeviceStatus } from '@/types/device.types'
import {
  DeviceTable,
  type CollectionOption,
} from './_components/device-table'

const LIST_SELECT = `
  id,
  title,
  model,
  year,
  price,
  status,
  created_at,
  updated_at,
  seller_id,
  country_id,
  state_id,
  city_id,
  brand:brands(id, slug, logo_url, brand_translations(lang_code, name)),
  category:categories(id, slug, category_translations(lang_code, name)),
  condition:conditions(id, slug, sort, condition_translations(lang_code, name, description)),
  seller:users!devices_seller_id_fkey(id, name, avatar_url, phone, city, country),
  country:countries!devices_country_id_fkey(id, name, emoji),
  state:states!devices_state_id_fkey(id, name, name_my),
  city:cities!devices_city_id_fkey(id, name, name_my),
  device_images(url, is_primary),
  collection_devices(
    collection:collections(id, slug, collection_translations(lang_code, name))
  )
`

type CollectionListRow = {
  id: string
  slug: string
  collection_translations: { lang_code: string; name: string }[] | null
}

interface DevicesPageSearchParams {
  q?: string
  brand_id?: string
  category_id?: string
  condition_id?: string
  status?: DeviceStatus
  min_price?: string
  max_price?: string
  sort?: 'newest' | 'relevance' | 'price_asc' | 'price_desc'
}

export default async function DevicesPage({
  searchParams,
}: {
  // Next.js 15: searchParams is a Promise
  searchParams: Promise<DevicesPageSearchParams>
}) {
  const supabase = await createSupabaseServerClient()
  const params = await searchParams

  const useFts = Boolean(
    params.q ||
      params.brand_id ||
      params.category_id ||
      params.condition_id ||
      params.min_price ||
      params.max_price ||
      params.status,
  )

  const collectionsQuery = supabase
    .from(Tables.collections)
    .select('id, slug, collection_translations(lang_code, name)')
    .order('sort', { ascending: true })
    .order('slug', { ascending: true })
    .returns<CollectionListRow[]>()

  let devices: DeviceListItem[] = []

  if (useFts) {
    // Use the search_devices RPC for filtered/keyword search, then hydrate
    // with the rich joins the table renders.
    const { data: hits, error: searchError } = await supabase.rpc(
      'search_devices',
      {
        search_query: params.q ?? null,
        p_brand_id: params.brand_id ?? null,
        p_category_id: params.category_id ?? null,
        p_condition_id: params.condition_id ?? null,
        p_status: params.status ?? 'pending',
        p_min_price: params.min_price ? Number(params.min_price) : null,
        p_max_price: params.max_price ? Number(params.max_price) : null,
        p_sort: params.sort ?? 'newest',
        p_page: 1,
        p_limit: 100,
      },
    )

    if (searchError) {
      throw new Error(`Failed to search devices: ${searchError.message}`)
    }

    const ids = ((hits ?? []) as { id: string }[]).map((h) => h.id)
    if (ids.length > 0) {
      const { data, error } = await supabase
        .from(Tables.devices)
        .select(LIST_SELECT)
        .in('id', ids)
        .returns<DeviceListItem[]>()

      if (error) {
        throw new Error(`Failed to load devices: ${error.message}`)
      }

      // Preserve the FTS ranking order.
      const order = new Map<string, number>(
        ids.map((id, idx) => [id, idx] as const),
      )
      devices = (data ?? []).slice().sort(
        (a, b) => (order.get(a.id) ?? 0) - (order.get(b.id) ?? 0),
      )
    }
  } else {
    const { data, error } = await supabase
      .from(Tables.devices)
      .select(LIST_SELECT)
      .order('created_at', { ascending: false })
      .returns<DeviceListItem[]>()

    if (error) {
      throw new Error(`Failed to load devices: ${error.message}`)
    }
    devices = data ?? []
  }

  const collectionsResult = await collectionsQuery
  if (collectionsResult.error) {
    throw new Error(
      `Failed to load collections: ${collectionsResult.error.message}`,
    )
  }

  const collectionOptions: CollectionOption[] = (
    collectionsResult.data ?? []
  ).map((c) => ({
    id: c.id,
    slug: c.slug,
    name: pickName(c.collection_translations, c.slug),
  }))

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Devices</h1>
        <p className="text-sm text-muted-foreground">
          Review, approve, and manage every listing submitted to the
          marketplace.
        </p>
      </div>

      <DeviceTable
        initialData={devices}
        availableCollections={collectionOptions}
      />
    </div>
  )
}
