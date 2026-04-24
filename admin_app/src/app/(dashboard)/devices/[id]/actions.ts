'use server'

import { revalidatePath } from 'next/cache'
import { redirect } from 'next/navigation'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'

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

export async function approveDevice(deviceId: string) {
  const supabase = await requireAdmin()

  const { data, error } = await supabase
    .from(Tables.devices)
    .update({ status: 'active', updated_at: new Date().toISOString() })
    .eq('id', deviceId)
    .select('id')

  if (error) throw new Error(error.message)
  if (!data || data.length === 0) {
    throw new Error(
      'Update affected 0 rows. Sign out and back in so your admin JWT is reissued, or check the devices RLS policies.',
    )
  }

  revalidatePath(Routes.devices)
  revalidatePath(Routes.device(deviceId))
}

export async function rejectDevice(deviceId: string) {
  const supabase = await requireAdmin()

  const { data, error } = await supabase
    .from(Tables.devices)
    .update({ status: 'rejected', updated_at: new Date().toISOString() })
    .eq('id', deviceId)
    .select('id')

  if (error) throw new Error(error.message)
  if (!data || data.length === 0) {
    throw new Error(
      'Update affected 0 rows. Sign out and back in so your admin JWT is reissued, or check the devices RLS policies.',
    )
  }

  revalidatePath(Routes.devices)
  revalidatePath(Routes.device(deviceId))
}

export async function deleteDevice(
  deviceId: string,
  opts?: { redirectToList?: boolean },
) {
  const supabase = await requireAdmin()

  const { data, error } = await supabase
    .from(Tables.devices)
    .delete()
    .eq('id', deviceId)
    .select('id')

  if (error) throw new Error(error.message)
  if (!data || data.length === 0) {
    throw new Error(
      'Delete affected 0 rows. Sign out and back in so your admin JWT is reissued, or check the devices RLS policies.',
    )
  }

  revalidatePath(Routes.devices)

  if (opts?.redirectToList) {
    redirect(Routes.devices)
  }
}
