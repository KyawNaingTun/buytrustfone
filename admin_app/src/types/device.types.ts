export type DeviceStatus = 'pending' | 'active' | 'sold' | 'rejected'

export const DEVICE_STATUSES: DeviceStatus[] = [
  'pending',
  'active',
  'sold',
  'rejected',
]

export type DeviceImage = {
  id: string
  url: string
  is_primary: boolean
  sort_order: number
}

export type BrandTranslation = { lang_code: string; name: string }
export type CategoryTranslation = { lang_code: string; name: string }
export type ConditionTranslation = {
  lang_code: string
  name: string
  description: string | null
}

export type BrandRef = {
  id: string
  slug: string
  logo_url: string | null
  brand_translations: BrandTranslation[] | null
}
export type CategoryRef = {
  id: string
  slug: string
  category_translations: CategoryTranslation[] | null
}
export type ConditionRef = {
  id: string
  slug: string
  sort: number
  condition_translations: ConditionTranslation[] | null
}

export type SellerRef = {
  id: string
  name: string | null
  avatar_url: string | null
  phone: string | null
  city: string | null
  country: string | null
}

export type CollectionMembershipTranslation = {
  lang_code: string
  name: string
}

export type CollectionMembership = {
  collection: {
    id: string
    slug: string
    collection_translations: CollectionMembershipTranslation[] | null
  } | null
}

export type CountryRef = {
  id: number
  name: string
  emoji: string | null
}

export type StateRef = {
  id: number
  name: string
  name_my: string | null
}

export type CityRef = {
  id: number
  name: string
  name_my: string | null
}

export type DeviceListItem = {
  id: string
  title: string
  model: string | null
  year: number | null
  price: number
  status: DeviceStatus
  created_at: string
  updated_at: string | null
  seller_id: string | null
  country_id: number
  state_id: number
  city_id: number
  brand: BrandRef | null
  category: CategoryRef | null
  condition: ConditionRef | null
  seller: SellerRef | null
  country: CountryRef | null
  state: StateRef | null
  city: CityRef | null
  device_images: Pick<DeviceImage, 'url' | 'is_primary'>[] | null
  collection_devices: CollectionMembership[] | null
}

export type DeviceDetail = DeviceListItem & {
  description: string | null
  warranty: string | null
  store_warranty_months: number | null
  has_certificate: boolean
  certificate_url: string | null
  specifications: Record<string, unknown> | null
  features: string[] | null
  device_images: DeviceImage[] | null
}
