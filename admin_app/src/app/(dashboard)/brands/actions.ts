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

function normalize(input: BrandFormValues) {
  const parsed = brandSchema.parse(input)
  return {
    name: parsed.name,
    logo_url: parsed.logo_url ? parsed.logo_url : null,
  }
}

export async function createBrand(input: BrandFormValues) {
  const supabase = await requireAdmin()
  const payload = normalize(input)

  const { error } = await supabase.from(Tables.brands).insert(payload)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A brand with that name already exists.')
    }
    throw new Error(error.message)
  }

  revalidatePath(Routes.brands)
}

export async function updateBrand(id: string, input: BrandFormValues) {
  const supabase = await requireAdmin()
  const payload = normalize(input)

  const { error } = await supabase
    .from(Tables.brands)
    .update(payload)
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A brand with that name already exists.')
    }
    throw new Error(error.message)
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
