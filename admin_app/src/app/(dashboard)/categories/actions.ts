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

function basePayload(values: CategoryFormValues) {
  return { slug: values.slug, sort: values.sort }
}

function translationRows(categoryId: string, values: CategoryFormValues) {
  const rows = [
    { category_id: categoryId, lang_code: 'en', name: values.name_en },
  ]
  if (values.name_my && values.name_my.trim().length > 0) {
    rows.push({
      category_id: categoryId,
      lang_code: 'my',
      name: values.name_my,
    })
  }
  return rows
}

export async function createCategory(input: CategoryFormValues) {
  const supabase = await requireAdmin()
  const values = categorySchema.parse(input)

  const { data: inserted, error } = await supabase
    .from(Tables.categories)
    .insert(basePayload(values))
    .select('id')
    .single()

  if (error || !inserted) {
    if (error?.code === '23505') {
      throw new Error('A category with that slug already exists.')
    }
    throw new Error(error?.message ?? 'Failed to create category.')
  }

  const { error: tErr } = await supabase
    .from(Tables.categoryTranslations)
    .upsert(translationRows(inserted.id, values), {
      onConflict: 'category_id,lang_code',
    })

  if (tErr) {
    throw new Error(`Category created but translations failed: ${tErr.message}`)
  }

  revalidatePath(Routes.categories)
}

export async function updateCategory(id: string, input: CategoryFormValues) {
  const supabase = await requireAdmin()
  const values = categorySchema.parse(input)

  const { error } = await supabase
    .from(Tables.categories)
    .update(basePayload(values))
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A category with that slug already exists.')
    }
    throw new Error(error.message)
  }

  const { error: tErr } = await supabase
    .from(Tables.categoryTranslations)
    .upsert(translationRows(id, values), {
      onConflict: 'category_id,lang_code',
    })

  if (tErr) {
    throw new Error(`Translations failed: ${tErr.message}`)
  }

  if (!values.name_my || values.name_my.trim().length === 0) {
    await supabase
      .from(Tables.categoryTranslations)
      .delete()
      .eq('category_id', id)
      .eq('lang_code', 'my')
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
