'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import {
  newsNotificationSchema,
  type NewsNotificationFormValues,
} from '@/lib/validations/news-notification.schema'

async function requireAdmin() {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user || user.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }
  return { supabase, user }
}

function rowFromValues(values: NewsNotificationFormValues) {
  return {
    title: values.title,
    body: values.body,
    action_type: values.action_type,
    action_url: values.action_url ? values.action_url : null,
    target: values.target,
  }
}

export async function createNewsNotification(input: NewsNotificationFormValues) {
  const { supabase, user } = await requireAdmin()
  const values = newsNotificationSchema.parse(input)

  const { error } = await supabase.from(Tables.newsNotifications).insert({
    ...rowFromValues(values),
    status: 'draft',
    created_by: user.id,
  })

  if (error) throw new Error(error.message)
  revalidatePath(Routes.newsNotifications)
}

export async function updateNewsNotification(
  id: string,
  input: NewsNotificationFormValues,
) {
  const { supabase } = await requireAdmin()
  const values = newsNotificationSchema.parse(input)

  const { data: existing, error: fetchErr } = await supabase
    .from(Tables.newsNotifications)
    .select('status')
    .eq('id', id)
    .single<{ status: string }>()

  if (fetchErr || !existing) throw new Error('News notification not found.')
  if (existing.status === 'sent') {
    throw new Error('Cannot edit a notification that has already been sent.')
  }

  const { error } = await supabase
    .from(Tables.newsNotifications)
    .update(rowFromValues(values))
    .eq('id', id)

  if (error) throw new Error(error.message)
  revalidatePath(Routes.newsNotifications)
}

export async function deleteNewsNotification(id: string) {
  const { supabase } = await requireAdmin()

  const { data: existing, error: fetchErr } = await supabase
    .from(Tables.newsNotifications)
    .select('status')
    .eq('id', id)
    .single<{ status: string }>()

  if (fetchErr || !existing) throw new Error('News notification not found.')
  if (existing.status === 'sent') {
    throw new Error('Cannot delete a notification that has already been sent.')
  }

  const { error } = await supabase
    .from(Tables.newsNotifications)
    .delete()
    .eq('id', id)

  if (error) throw new Error(error.message)
  revalidatePath(Routes.newsNotifications)
}

export async function sendNewsNotification(id: string) {
  await requireAdmin()

  const backendUrl = process.env.BACKEND_API_URL
  if (!backendUrl) {
    throw new Error('BACKEND_API_URL is not configured.')
  }

  const supabase = await createSupabaseServerClient()
  const {
    data: { session },
  } = await supabase.auth.getSession()

  if (!session?.access_token) throw new Error('No active session.')

  const response = await fetch(`${backendUrl}/api/news-notifications/${id}/send`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${session.access_token}`,
      'Content-Type': 'application/json',
    },
    cache: 'no-store',
  })

  if (!response.ok) {
    const text = await response.text()
    throw new Error(`Send failed: ${response.status} ${text}`)
  }

  revalidatePath(Routes.newsNotifications)
}
