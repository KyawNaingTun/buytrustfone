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

export async function createCondition(input: ConditionFormValues) {
  const supabase = await requireAdmin()
  const { name } = conditionSchema.parse(input)

  const { error } = await supabase.from(Tables.conditions).insert({ name })

  if (error) {
    if (error.code === '23505') {
      throw new Error('A condition with that name already exists.')
    }
    throw new Error(error.message)
  }

  revalidatePath(Routes.conditions)
}

export async function updateCondition(id: string, input: ConditionFormValues) {
  const supabase = await requireAdmin()
  const { name } = conditionSchema.parse(input)

  const { error } = await supabase
    .from(Tables.conditions)
    .update({ name })
    .eq('id', id)

  if (error) {
    if (error.code === '23505') {
      throw new Error('A condition with that name already exists.')
    }
    throw new Error(error.message)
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
