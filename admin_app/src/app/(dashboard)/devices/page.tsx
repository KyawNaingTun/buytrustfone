import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import type { DeviceListItem } from '@/types/device.types'
import { DeviceTable } from './_components/device-table'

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
  brand:brands(id, name, logo_url),
  category:categories(id, name),
  condition:conditions(id, name),
  seller:users!devices_seller_id_fkey(id, name, avatar_url, phone, city, country),
  device_images(url, is_primary)
`

export default async function DevicesPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.devices)
    .select(LIST_SELECT)
    .order('created_at', { ascending: false })
    .returns<DeviceListItem[]>()

  if (error) {
    throw new Error(`Failed to load devices: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Devices</h1>
        <p className="text-sm text-muted-foreground">
          Review, approve, and manage every listing submitted to the
          marketplace.
        </p>
      </div>

      <DeviceTable initialData={data ?? []} />
    </div>
  )
}
