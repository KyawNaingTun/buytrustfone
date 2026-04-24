'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import {
  categorySchema,
  type CategoryFormValues,
} from '@/lib/validations/category.schema'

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

export async function createCategory(input: CategoryFormValues) {
  const supabase = await requireAdmin()
  const { name } = categorySchema.parse(input)

  const { error } = await supabase.from(Tables.categories).insert({ name })

  if (error) {
    if (error.code === '23505') {
      throw new Error('A category with that name already exists.')
    }
    throw new Error(error.message)
  }

  revalidatePath(Routes.categories)
}

export async function updateCategory(id: string, input: CategoryFormValues) {
  const supabase = await requireAdmin()
  const { name } = categorySchema.parse(input)

  const { error } = await supabase
    .from(Tables.categories)
    .update({ name })
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A category with that name already exists.')
    }
    throw new Error(error.message)
  }

  revalidatePath(Routes.categories)
}

export async function deleteCategory(id: string) {
  const supabase = await requireAdmin()

  const { count, error: countErr } = await supabase
    .from(Tables.devices)
    .select('*', { count: 'exact', head: true })
    .eq('category_id', id)

  if (countErr) throw new Error(countErr.message)

  if ((count ?? 0) > 0) {
    throw new Error(
      `Cannot delete: ${count} device${count === 1 ? '' : 's'} still reference this category.`,
    )
  }

  const { error } = await supabase.from(Tables.categories).delete().eq('id', id)
  if (error) throw new Error(error.message)

  revalidatePath(Routes.categories)
}
