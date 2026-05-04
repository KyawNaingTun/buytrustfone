'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Routes } from '@/lib/constants/routes'

async function getAdminToken(): Promise<string> {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user || user.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }
  const {
    data: { session },
  } = await supabase.auth.getSession()
  if (!session?.access_token) throw new Error('No active session')
  return session.access_token
}

function backendUrl(): string {
  const url = process.env.BACKEND_API_URL
  if (!url) throw new Error('BACKEND_API_URL is not configured.')
  return url
}

export async function approveTopup(requestId: string) {
  const token = await getAdminToken()
  const response = await fetch(
    `${backendUrl()}/api/credits/topup/${requestId}/approve`,
    {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}` },
      cache: 'no-store',
    },
  )
  if (!response.ok) {
    const text = await response.text()
    throw new Error(`Approval failed: ${response.status} ${text}`)
  }
  revalidatePath(Routes.credits)
}

export async function rejectTopup(requestId: string, note: string) {
  const trimmed = note.trim()
  if (trimmed.length === 0) {
    throw new Error('Rejection note is required.')
  }

  const token = await getAdminToken()
  const response = await fetch(
    `${backendUrl()}/api/credits/topup/${requestId}/reject`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ note: trimmed }),
      cache: 'no-store',
    },
  )
  if (!response.ok) {
    const text = await response.text()
    throw new Error(`Rejection failed: ${response.status} ${text}`)
  }
  revalidatePath(Routes.credits)
}
