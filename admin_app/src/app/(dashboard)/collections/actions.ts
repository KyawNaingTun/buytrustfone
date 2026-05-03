'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import {
  collectionSchema,
  type CollectionFormValues,
} from '@/lib/validations/collection.schema'

async function requireAdmin() {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }
  return supabase
}

function basePayload(values: CollectionFormValues) {
  return {
    slug: values.slug,
    style: values.style,
    image_url: values.image_url ? values.image_url : null,
    sort: values.sort,
  }
}

function translationRows(collectionId: string, values: CollectionFormValues) {
  const rows: Array<{
    collection_id: string
    lang_code: string
    name: string
    description: string | null
  }> = [
    {
      collection_id: collectionId,
      lang_code: 'en',
      name: values.name_en,
      description:
        values.description_en && values.description_en.trim().length > 0
          ? values.description_en
          : null,
    },
  ]
  if (values.name_my && values.name_my.trim().length > 0) {
    rows.push({
      collection_id: collectionId,
      lang_code: 'my',
      name: values.name_my,
      description:
        values.description_my && values.description_my.trim().length > 0
          ? values.description_my
          : null,
    })
  }
  return rows
}

export async function createCollection(input: CollectionFormValues) {
  const supabase = await requireAdmin()
  const values = collectionSchema.parse(input)

  const { data: inserted, error } = await supabase
    .from(Tables.collections)
    .insert(basePayload(values))
    .select('id')
    .single()

  if (error || !inserted) {
    if (error?.code === '23505') {
      throw new Error('A collection with that slug already exists.')
    }
    throw new Error(error?.message ?? 'Failed to create collection.')
  }

  const { error: tErr } = await supabase
    .from(Tables.collectionTranslations)
    .upsert(translationRows(inserted.id, values), {
      onConflict: 'collection_id,lang_code',
    })

  if (tErr) {
    throw new Error(
      `Collection created but translations failed: ${tErr.message}`,
    )
  }

  revalidatePath(Routes.collections)
  return { id: inserted.id }
}

export async function updateCollection(
  id: string,
  input: CollectionFormValues,
) {
  const supabase = await requireAdmin()
  const values = collectionSchema.parse(input)

  const { error } = await supabase
    .from(Tables.collections)
    .update(basePayload(values))
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A collection with that slug already exists.')
    }
    throw new Error(error.message)
  }

  const { error: tErr } = await supabase
    .from(Tables.collectionTranslations)
    .upsert(translationRows(id, values), {
      onConflict: 'collection_id,lang_code',
    })

  if (tErr) {
    throw new Error(`Translations failed: ${tErr.message}`)
  }

  if (!values.name_my || values.name_my.trim().length === 0) {
    await supabase
      .from(Tables.collectionTranslations)
      .delete()
      .eq('collection_id', id)
      .eq('lang_code', 'my')
  }

  revalidatePath(Routes.collections)
  revalidatePath(Routes.collection(id))
}

export async function deleteCollection(id: string) {
  const supabase = await requireAdmin()

  const { error } = await supabase
    .from(Tables.collections)
    .delete()
    .eq('id', id)
  if (error) throw new Error(error.message)

  revalidatePath(Routes.collections)
}

export async function addDevicesToCollection(
  collectionId: string,
  deviceIds: string[],
) {
  if (deviceIds.length === 0) return
  const supabase = await requireAdmin()

  const { data: existing, error: maxErr } = await supabase
    .from(Tables.collectionDevices)
    .select('sort')
    .eq('collection_id', collectionId)
    .order('sort', { ascending: false })
    .limit(1)

  if (maxErr) throw new Error(maxErr.message)
  const startSort = (existing?.[0]?.sort ?? -1) + 1

  const rows = deviceIds.map((deviceId, idx) => ({
    collection_id: collectionId,
    device_id: deviceId,
    sort: startSort + idx,
  }))

  const { error } = await supabase
    .from(Tables.collectionDevices)
    .upsert(rows, { onConflict: 'collection_id,device_id' })

  if (error) throw new Error(error.message)

  revalidatePath(Routes.collection(collectionId))
}

export async function removeDeviceFromCollection(
  collectionId: string,
  deviceId: string,
) {
  const supabase = await requireAdmin()

  const { error } = await supabase
    .from(Tables.collectionDevices)
    .delete()
    .eq('collection_id', collectionId)
    .eq('device_id', deviceId)

  if (error) throw new Error(error.message)

  revalidatePath(Routes.collection(collectionId))
}

export async function reorderCollectionDevices(
  collectionId: string,
  orderedDeviceIds: string[],
) {
  const supabase = await requireAdmin()

  const updates = orderedDeviceIds.map((deviceId, idx) =>
    supabase
      .from(Tables.collectionDevices)
      .update({ sort: idx })
      .eq('collection_id', collectionId)
      .eq('device_id', deviceId),
  )

  const results = await Promise.all(updates)
  const firstError = results.find((r) => r.error)?.error
  if (firstError) throw new Error(firstError.message)

  revalidatePath(Routes.collection(collectionId))
}
