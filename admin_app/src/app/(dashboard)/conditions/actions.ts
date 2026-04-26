'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import {
  conditionSchema,
  type ConditionFormValues,
} from '@/lib/validations/condition.schema'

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

function basePayload(values: ConditionFormValues) {
  return { slug: values.slug, sort: values.sort }
}

function translationRows(conditionId: string, values: ConditionFormValues) {
  const rows: Array<{
    condition_id: string
    lang_code: string
    name: string
    description: string | null
  }> = [
    {
      condition_id: conditionId,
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
      condition_id: conditionId,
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

export async function createCondition(input: ConditionFormValues) {
  const supabase = await requireAdmin()
  const values = conditionSchema.parse(input)

  const { data: inserted, error } = await supabase
    .from(Tables.conditions)
    .insert(basePayload(values))
    .select('id')
    .single()

  if (error || !inserted) {
    if (error?.code === '23505') {
      throw new Error('A condition with that slug already exists.')
    }
    throw new Error(error?.message ?? 'Failed to create condition.')
  }

  const { error: tErr } = await supabase
    .from(Tables.conditionTranslations)
    .upsert(translationRows(inserted.id, values), {
      onConflict: 'condition_id,lang_code',
    })

  if (tErr) {
    throw new Error(
      `Condition created but translations failed: ${tErr.message}`,
    )
  }

  revalidatePath(Routes.conditions)
}

export async function updateCondition(id: string, input: ConditionFormValues) {
  const supabase = await requireAdmin()
  const values = conditionSchema.parse(input)

  const { error } = await supabase
    .from(Tables.conditions)
    .update(basePayload(values))
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A condition with that slug already exists.')
    }
    throw new Error(error.message)
  }

  const { error: tErr } = await supabase
    .from(Tables.conditionTranslations)
    .upsert(translationRows(id, values), {
      onConflict: 'condition_id,lang_code',
    })

  if (tErr) {
    throw new Error(`Translations failed: ${tErr.message}`)
  }

  if (!values.name_my || values.name_my.trim().length === 0) {
    await supabase
      .from(Tables.conditionTranslations)
      .delete()
      .eq('condition_id', id)
      .eq('lang_code', 'my')
  }

  revalidatePath(Routes.conditions)
}

export async function deleteCondition(id: string) {
  const supabase = await requireAdmin()

  const { count, error: countErr } = await supabase
    .from(Tables.devices)
    .select('*', { count: 'exact', head: true })
    .eq('condition_id', id)

  if (countErr) throw new Error(countErr.message)

  if ((count ?? 0) > 0) {
    throw new Error(
      `Cannot delete: ${count} device${count === 1 ? '' : 's'} still reference this condition.`,
    )
  }

  const { error } = await supabase.from(Tables.conditions).delete().eq('id', id)
  if (error) throw new Error(error.message)

  revalidatePath(Routes.conditions)
}
