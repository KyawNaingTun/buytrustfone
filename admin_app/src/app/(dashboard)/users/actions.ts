'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { createSupabaseServiceClient } from '@/lib/supabase/service-client'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'

export async function setUserVerified(userId: string, verified: boolean) {
  // 1. Authorize via the user's session.
  const session = await createSupabaseServerClient()
  const {
    data: { user },
  } = await session.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }

  // 2. Perform the write with the service-role key. The verified columns are
  //    guarded by a trigger that only lets service_role / admin-claim
  //    callers through; using service_role here makes the update reliable
  //    regardless of whether the admin's JWT carries the role claim.
  const admin = createSupabaseServiceClient()
  const { error } = await admin
    .from(Tables.users)
    .update({
      is_verified: verified,
      verified_at: verified ? new Date().toISOString() : null,
    })
    .eq('id', userId)

  if (error) {
    throw new Error(`Failed to update verification: ${error.message}`)
  }

  revalidatePath(Routes.users)
  revalidatePath(Routes.user(userId))
}
