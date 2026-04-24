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

export type BrandRef = { id: string; name: string; logo_url: string | null }
export type CategoryRef = { id: string; name: string }
export type ConditionRef = { id: string; name: string }
export type SellerRef = {
  id: string
  name: string | null
  avatar_url: string | null
  phone: string | null
  city: string | null
  country: string | null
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
  brand: BrandRef | null
  category: CategoryRef | null
  condition: ConditionRef | null
  seller: SellerRef | null
  device_images: Pick<DeviceImage, 'url' | 'is_primary'>[] | null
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
