import Link from 'next/link'
import { notFound } from 'next/navigation'
import { ArrowLeft } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import { pickName } from '@/lib/i18n/pick-translation'
import {
  CollectionDevicesManager,
  type AssignedDevice,
  type CandidateDevice,
} from './_components/collection-devices-manager'

type CollectionRow = {
  id: string
  slug: string
  collection_translations: { lang_code: string; name: string }[] | null
}

type AssignedRow = {
  device_id: string
  sort: number
  device: {
    id: string
    title: string
    price: number
    status: string
    seller_id: string | null
    brand: {
      slug: string
      brand_translations: { lang_code: string; name: string }[] | null
    } | null
    device_images: { url: string; is_primary: boolean }[] | null
  } | null
}

type CandidateRow = {
  id: string
  title: string
  price: number
  status: string
  brand: {
    slug: string
    brand_translations: { lang_code: string; name: string }[] | null
  } | null
}

export default async function CollectionDetailPage({
  params,
}: {
  params: Promise<{ id: string }>
}) {
  const { id } = await params
  const supabase = await createSupabaseServerClient()

  const { data: collection, error: collectionErr } = await supabase
    .from(Tables.collections)
    .select('id, slug, collection_translations(lang_code, name)')
    .eq('id', id)
    .maybeSingle<CollectionRow>()

  if (collectionErr) {
    throw new Error(`Failed to load collection: ${collectionErr.message}`)
  }
  if (!collection) notFound()

  const { data: assignedRows, error: assignedErr } = await supabase
    .from(Tables.collectionDevices)
    .select(
      'device_id, sort, ' +
        'device:devices!inner(id, title, price, status, seller_id, ' +
        'brand:brands(slug, brand_translations(lang_code, name)), ' +
        'device_images(url, is_primary))',
    )
    .eq('collection_id', id)
    .order('sort', { ascending: true })
    .returns<AssignedRow[]>()

  if (assignedErr) {
    throw new Error(`Failed to load assigned devices: ${assignedErr.message}`)
  }

  const assignedDevices: AssignedDevice[] = (assignedRows ?? [])
    .filter((row): row is AssignedRow & { device: NonNullable<AssignedRow['device']> } =>
      row.device !== null,
    )
    .map((row) => ({
      id: row.device.id,
      title: row.device.title,
      price: row.device.price,
      status: row.device.status,
      sort: row.sort,
      brand: row.device.brand
        ? pickName(
            row.device.brand.brand_translations,
            row.device.brand.slug,
          )
        : null,
      thumbnail:
        row.device.device_images?.find((img) => img.is_primary)?.url ??
        row.device.device_images?.[0]?.url ??
        null,
    }))

  const assignedIds = new Set(assignedDevices.map((d) => d.id))

  const { data: candidateRows, error: candidateErr } = await supabase
    .from(Tables.devices)
    .select(
      'id, title, price, status, ' +
        'brand:brands(slug, brand_translations(lang_code, name))',
    )
    .order('created_at', { ascending: false })
    .limit(200)
    .returns<CandidateRow[]>()

  if (candidateErr) {
    throw new Error(`Failed to load devices: ${candidateErr.message}`)
  }

  const candidates: CandidateDevice[] = (candidateRows ?? [])
    .filter((d) => !assignedIds.has(d.id))
    .map((d) => ({
      id: d.id,
      title: d.title,
      price: d.price,
      status: d.status,
      brand: d.brand
        ? pickName(d.brand.brand_translations, d.brand.slug)
        : null,
    }))

  const collectionName =
    pickName(collection.collection_translations, collection.slug)

  return (
    <div className="space-y-6">
      <div className="space-y-2">
        <Button asChild variant="ghost" size="sm" className="-ml-3 gap-1">
          <Link href={Routes.collections}>
            <ArrowLeft className="size-4" />
            Back to collections
          </Link>
        </Button>
        <div>
          <h1 className="text-2xl font-semibold tracking-tight">
            {collectionName}
          </h1>
          <p className="text-sm text-muted-foreground">
            <span className="font-mono text-xs">{collection.slug}</span> · manage
            the devices that appear in this collection.
          </p>
        </div>
      </div>

      <CollectionDevicesManager
        collectionId={collection.id}
        assigned={assignedDevices}
        candidates={candidates}
      />
    </div>
  )
}
