import Image from 'next/image'
import Link from 'next/link'
import { notFound } from 'next/navigation'
import { format } from 'date-fns'
import { ArrowLeft } from 'lucide-react'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import { pickName } from '@/lib/i18n/pick-translation'
import type { DeviceDetail } from '@/types/device.types'
import { DeviceStatusBadge } from '../_components/device-status-badge'
import { DeviceDetailActions } from './_components/device-detail-actions'

const DETAIL_SELECT = `
  id,
  title,
  description,
  model,
  year,
  price,
  status,
  warranty,
  store_warranty_months,
  has_certificate,
  certificate_url,
  specifications,
  features,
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
  device_images(id, url, is_primary, sort_order)
`

function formatCurrency(value: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: 0,
  }).format(value)
}

export default async function DeviceDetailPage({
  params,
}: {
  params: Promise<{ id: string }>
}) {
  const { id } = await params
  const supabase = await createSupabaseServerClient()

  const { data: device, error } = await supabase
    .from(Tables.devices)
    .select(DETAIL_SELECT)
    .eq('id', id)
    .maybeSingle<DeviceDetail>()

  if (error) throw new Error(`Failed to load device: ${error.message}`)
  if (!device) notFound()

  const sortedImages = [...(device.device_images ?? [])].sort((a, b) => {
    if (a.is_primary !== b.is_primary) return a.is_primary ? -1 : 1
    return a.sort_order - b.sort_order
  })
  const primary = sortedImages[0]
  const thumbs = sortedImages.slice(1)

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
        <div className="space-y-2">
          <Button asChild variant="ghost" size="sm" className="-ml-3 gap-1">
            <Link href={Routes.devices}>
              <ArrowLeft className="size-4" />
              Back to devices
            </Link>
          </Button>
          <div className="flex flex-wrap items-center gap-3">
            <h1 className="text-2xl font-semibold tracking-tight">
              {device.title}
            </h1>
            <DeviceStatusBadge status={device.status} />
          </div>
          <p className="text-sm text-muted-foreground">
            Submitted{' '}
            {format(new Date(device.created_at), 'dd MMM yyyy, HH:mm')}
          </p>
        </div>

        <DeviceDetailActions deviceId={device.id} status={device.status} />
      </div>

      <div className="grid gap-6 lg:grid-cols-3">
        <div className="space-y-6 lg:col-span-2">
          <Card>
            <CardHeader>
              <CardTitle>Images</CardTitle>
              <CardDescription>
                {sortedImages.length} image
                {sortedImages.length === 1 ? '' : 's'} uploaded by the seller.
              </CardDescription>
            </CardHeader>
            <CardContent>
              {primary ? (
                <div className="space-y-3">
                  <div className="relative aspect-video overflow-hidden rounded-md bg-muted">
                    <Image
                      src={primary.url}
                      alt={device.title}
                      fill
                      sizes="(min-width: 1024px) 640px, 100vw"
                      className="object-cover"
                      priority
                    />
                  </div>
                  {thumbs.length > 0 ? (
                    <div className="grid grid-cols-4 gap-2 sm:grid-cols-6">
                      {thumbs.map((img) => (
                        <div
                          key={img.id}
                          className="relative aspect-square overflow-hidden rounded-md bg-muted"
                        >
                          <Image
                            src={img.url}
                            alt=""
                            fill
                            sizes="120px"
                            className="object-cover"
                          />
                        </div>
                      ))}
                    </div>
                  ) : null}
                </div>
              ) : (
                <p className="text-sm text-muted-foreground">
                  No images uploaded.
                </p>
              )}
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle>Details</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <DetailRow label="Price" value={formatCurrency(device.price)} />
              <DetailRow
                label="Brand"
                value={
                  device.brand
                    ? pickName(device.brand.brand_translations, device.brand.slug)
                    : '—'
                }
              />
              <DetailRow label="Model" value={device.model ?? '—'} />
              <DetailRow
                label="Year"
                value={device.year ? String(device.year) : '—'}
              />
              <DetailRow
                label="Category"
                value={
                  device.category
                    ? pickName(
                        device.category.category_translations,
                        device.category.slug,
                      )
                    : '—'
                }
              />
              <DetailRow
                label="Condition"
                value={
                  device.condition
                    ? pickName(
                        device.condition.condition_translations,
                        device.condition.slug,
                      )
                    : '—'
                }
              />
              <DetailRow
                label="Warranty"
                value={
                  device.warranty && device.warranty !== 'none'
                    ? `${device.warranty}${
                        device.store_warranty_months
                          ? ` (${device.store_warranty_months} months)`
                          : ''
                      }`
                    : 'None'
                }
              />
              <DetailRow
                label="Certified"
                value={
                  device.has_certificate
                    ? device.certificate_url
                      ? 'Yes (attached)'
                      : 'Yes'
                    : 'No'
                }
              />
              <DetailRow
                label="Location"
                value={
                  device.city && device.state && device.country
                    ? `${device.country.emoji ? device.country.emoji + ' ' : ''}${device.city.name}, ${device.state.name}, ${device.country.name}`
                    : '—'
                }
              />

              {device.description ? (
                <>
                  <Separator />
                  <div>
                    <p className="text-xs font-medium uppercase text-muted-foreground">
                      Description
                    </p>
                    <p className="mt-1 whitespace-pre-wrap text-sm">
                      {device.description}
                    </p>
                  </div>
                </>
              ) : null}

              {device.features && device.features.length > 0 ? (
                <>
                  <Separator />
                  <div>
                    <p className="text-xs font-medium uppercase text-muted-foreground">
                      Features
                    </p>
                    <ul className="mt-2 flex flex-wrap gap-2">
                      {device.features.map((feature) => (
                        <li
                          key={feature}
                          className="rounded-md border bg-muted/40 px-2 py-1 text-xs"
                        >
                          {feature}
                        </li>
                      ))}
                    </ul>
                  </div>
                </>
              ) : null}
            </CardContent>
          </Card>
        </div>

        <Card className="h-fit">
          <CardHeader>
            <CardTitle>Seller</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3">
            {device.seller ? (
              <>
                <div>
                  <p className="text-sm font-medium">
                    {device.seller.name ?? 'Unnamed user'}
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {device.seller.id}
                  </p>
                </div>
                <Separator />
                <DetailRow
                  label="Phone"
                  value={device.seller.phone ?? '—'}
                />
                <DetailRow
                  label="Location"
                  value={
                    [device.seller.city, device.seller.country]
                      .filter(Boolean)
                      .join(', ') || '—'
                  }
                />
                {device.seller_id ? (
                  <Button asChild variant="outline" size="sm" className="w-full">
                    <Link href={Routes.user(device.seller_id)}>
                      View seller profile
                    </Link>
                  </Button>
                ) : null}
              </>
            ) : (
              <p className="text-sm text-muted-foreground">
                Seller information is unavailable.
              </p>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  )
}

function DetailRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex items-center justify-between gap-4">
      <span className="text-xs font-medium uppercase text-muted-foreground">
        {label}
      </span>
      <span className="text-sm">{value}</span>
    </div>
  )
}
