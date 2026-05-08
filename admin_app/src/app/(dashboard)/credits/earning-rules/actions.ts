'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'

async function requireAdmin() {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user || user.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }
  return { supabase, adminId: user.id }
}

interface UpdateInput {
  amount: number
  isActive: boolean
}

/**
 * Updates a single earning rule. Admins can edit the reward amount and
 * toggle active state. Inactive rules silently no-op in the DB triggers,
 * so disabling here stops new earnings without breaking past awards.
 */
export async function updateEarningRule(key: string, input: UpdateInput) {
  if (!Number.isInteger(input.amount) || input.amount < 0) {
    throw new Error('Amount must be a non-negative whole number.')
  }

  const { supabase, adminId } = await requireAdmin()

  const { data, error } = await supabase
    .from(Tables.creditEarningRules)
    .update({
      amount: input.amount,
      is_active: input.isActive,
      updated_by: adminId,
    })
    .eq('key', key)
    .select('key')

  if (error) throw new Error(error.message)
  if (!data || data.length === 0) {
    throw new Error(
      `Rule "${key}" not found. Sign out and back in so your admin JWT is reissued.`,
    )
  }

  revalidatePath(Routes.creditEarningRules)
  revalidatePath(Routes.credits)
}
