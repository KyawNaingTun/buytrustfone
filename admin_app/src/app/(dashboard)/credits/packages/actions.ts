'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import {
  creditPackageSchema,
  type CreditPackageFormValues,
} from '@/lib/validations/credit-package.schema'

async function requireAdmin() {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user || user.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }
  return { supabase }
}

export async function createCreditPackage(values: CreditPackageFormValues) {
  const { supabase } = await requireAdmin()
  const data = creditPackageSchema.parse(values)

  const { error } = await supabase.from(Tables.creditPackages).insert(data)
  if (error) throw new Error(error.message)
  revalidatePath(Routes.creditPackages)
  revalidatePath(Routes.credits)
}

export async function updateCreditPackage(
  id: string,
  values: CreditPackageFormValues,
) {
  const { supabase } = await requireAdmin()
  const data = creditPackageSchema.parse(values)

  const { error } = await supabase
    .from(Tables.creditPackages)
    .update(data)
    .eq('id', id)
  if (error) throw new Error(error.message)
  revalidatePath(Routes.creditPackages)
  revalidatePath(Routes.credits)
}

export async function deleteCreditPackage(id: string) {
  const { supabase } = await requireAdmin()
  const { error } = await supabase
    .from(Tables.creditPackages)
    .delete()
    .eq('id', id)
  if (error) throw new Error(error.message)
  revalidatePath(Routes.creditPackages)
}
