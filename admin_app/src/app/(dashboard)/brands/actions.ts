'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import {
  brandSchema,
  type BrandFormValues,
} from '@/lib/validations/brand.schema'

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

function basePayload(values: BrandFormValues) {
  return {
    slug: values.slug,
    logo_url: values.logo_url ? values.logo_url : null,
    sort: values.sort,
  }
}

function translationRows(brandId: string, values: BrandFormValues) {
  const rows = [{ brand_id: brandId, lang_code: 'en', name: values.name_en }]
  if (values.name_my && values.name_my.trim().length > 0) {
    rows.push({ brand_id: brandId, lang_code: 'my', name: values.name_my })
  }
  return rows
}

export async function createBrand(input: BrandFormValues) {
  const supabase = await requireAdmin()
  const values = brandSchema.parse(input)

  const { data: inserted, error } = await supabase
    .from(Tables.brands)
    .insert(basePayload(values))
    .select('id')
    .single()

  if (error || !inserted) {
    if (error?.code === '23505') {
      throw new Error('A brand with that slug already exists.')
    }
    throw new Error(error?.message ?? 'Failed to create brand.')
  }

  const { error: tErr } = await supabase
    .from(Tables.brandTranslations)
    .upsert(translationRows(inserted.id, values), {
      onConflict: 'brand_id,lang_code',
    })

  if (tErr) {
    throw new Error(`Brand created but translations failed: ${tErr.message}`)
  }

  revalidatePath(Routes.brands)
}

export async function updateBrand(id: string, input: BrandFormValues) {
  const supabase = await requireAdmin()
  const values = brandSchema.parse(input)

  const { error } = await supabase
    .from(Tables.brands)
    .update(basePayload(values))
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A brand with that slug already exists.')
    }
    throw new Error(error.message)
  }

  const { error: tErr } = await supabase
    .from(Tables.brandTranslations)
    .upsert(translationRows(id, values), {
      onConflict: 'brand_id,lang_code',
    })

  if (tErr) {
    throw new Error(`Translations failed: ${tErr.message}`)
  }

  if (!values.name_my || values.name_my.trim().length === 0) {
    await supabase
      .from(Tables.brandTranslations)
      .delete()
      .eq('brand_id', id)
      .eq('lang_code', 'my')
  }

  revalidatePath(Routes.brands)
}

export async function deleteBrand(id: string) {
  const supabase = await requireAdmin()

  const { count, error: countErr } = await supabase
    .from(Tables.devices)
    .select('*', { count: 'exact', head: true })
    .eq('brand_id', id)

  if (countErr) throw new Error(countErr.message)

  if ((count ?? 0) > 0) {
    throw new Error(
      `Cannot delete: ${count} device${count === 1 ? '' : 's'} still reference this brand.`,
    )
  }

  const { error } = await supabase.from(Tables.brands).delete().eq('id', id)
  if (error) throw new Error(error.message)

  revalidatePath(Routes.brands)
}
