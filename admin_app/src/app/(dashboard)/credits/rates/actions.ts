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

/**
 * Updates a single spend rate. After the DB write succeeds, asks the API to
 * drop its in-memory rate cache so the change is visible on the next charge
 * rather than after the cache TTL.
 */
export async function updateSpendRate(key: string, amount: number) {
  if (!Number.isInteger(amount) || amount < 0) {
    throw new Error('Amount must be a non-negative whole number.')
  }

  const { supabase, adminId } = await requireAdmin()

  const { data, error } = await supabase
    .from(Tables.creditSpendRates)
    .update({ amount, updated_by: adminId })
    .eq('key', key)
    .select('key')

  if (error) throw new Error(error.message)
  if (!data || data.length === 0) {
    throw new Error(
      `Rate "${key}" not found. Sign out and back in so your admin JWT is reissued.`,
    )
  }

  await invalidateBackendCache()

  revalidatePath(Routes.creditRates)
  revalidatePath(Routes.credits)
}

async function invalidateBackendCache() {
  const backendUrl = process.env.BACKEND_API_URL
  if (!backendUrl) return // Cache will refresh on next TTL — soft fallback.

  const supabase = await createSupabaseServerClient()
  const {
    data: { session },
  } = await supabase.auth.getSession()
  if (!session?.access_token) return

  try {
    await fetch(`${backendUrl}/api/credits/rates/invalidate-cache`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${session.access_token}` },
      cache: 'no-store',
    })
  } catch {
    // Non-fatal — the rate is updated in the DB, the API will pick it up on
    // the next cache miss.
  }
}
