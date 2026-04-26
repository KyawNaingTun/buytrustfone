'use server'

import { revalidatePath } from 'next/cache'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import type { SupabaseClient } from '@supabase/supabase-js'
import type { MessageRow } from '@/types/safe-trading.types'

async function requireAdmin(): Promise<{
  supabase: SupabaseClient
  adminId: string
}> {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }
  return { supabase, adminId: user.id }
}

function revalidateRequest(requestId: string) {
  revalidatePath(Routes.safeTrading)
  revalidatePath(Routes.safeTradingRequest(requestId))
}

function rlsHint(op: string): string {
  return `${op} affected 0 rows. Sign out and back in so your admin JWT is reissued, or check the safe_trading_requests RLS policies.`
}

export async function acceptSafeTradingRequest(requestId: string) {
  const { supabase, adminId } = await requireAdmin()

  const { data: request, error: fetchErr } = await supabase
    .from(Tables.safeTradingRequests)
    .select('id, conversation_id, status')
    .eq('id', requestId)
    .maybeSingle<{
      id: string
      conversation_id: string | null
      status: string | null
    }>()

  if (fetchErr) throw new Error(fetchErr.message)
  if (!request) throw new Error('Safe trading request not found')
  if (request.status !== 'pending') {
    throw new Error(`Request is already ${request.status}`)
  }
  if (!request.conversation_id) {
    throw new Error('Safe trading request has no conversation to join')
  }

  const { data: updated, error: updateErr } = await supabase
    .from(Tables.safeTradingRequests)
    .update({ status: 'accepted', admin_id: adminId })
    .eq('id', requestId)
    .select('id')

  if (updateErr) throw new Error(updateErr.message)
  if (!updated || updated.length === 0) throw new Error(rlsHint('Update'))

  const { error: participantErr } = await supabase
    .from(Tables.conversationParticipants)
    .upsert(
      {
        conversation_id: request.conversation_id,
        user_id: adminId,
        role: 'admin',
      },
      { onConflict: 'conversation_id,user_id' },
    )

  if (participantErr) throw new Error(participantErr.message)

  const { error: convoErr } = await supabase
    .from(Tables.conversations)
    .update({ is_group_chat: true })
    .eq('id', request.conversation_id)

  if (convoErr) throw new Error(convoErr.message)

  revalidateRequest(requestId)
}

async function transitionStatus(
  requestId: string,
  newStatus: string,
  opts: {
    allowFrom: string[]
    timestampField?: 'payment_verified_at' | 'delivery_verified_at' | 'completed_at'
  },
) {
  const { supabase } = await requireAdmin()

  const { data: request, error: fetchErr } = await supabase
    .from(Tables.safeTradingRequests)
    .select('id, status')
    .eq('id', requestId)
    .maybeSingle<{ id: string; status: string | null }>()

  if (fetchErr) throw new Error(fetchErr.message)
  if (!request) throw new Error('Safe trading request not found')
  if (!request.status || !opts.allowFrom.includes(request.status)) {
    throw new Error(
      `Cannot move request from "${request.status ?? 'unknown'}" to "${newStatus}"`,
    )
  }

  const update: Record<string, unknown> = { status: newStatus }
  if (opts.timestampField) {
    update[opts.timestampField] = new Date().toISOString()
  }

  const { data, error } = await supabase
    .from(Tables.safeTradingRequests)
    .update(update)
    .eq('id', requestId)
    .select('id')

  if (error) throw new Error(error.message)
  if (!data || data.length === 0) throw new Error(rlsHint('Update'))

  revalidateRequest(requestId)
}

export async function rejectSafeTradingRequest(requestId: string) {
  await transitionStatus(requestId, 'rejected', {
    allowFrom: ['pending'],
  })
}

export async function verifyPayment(requestId: string) {
  await transitionStatus(requestId, 'payment_verified', {
    allowFrom: ['accepted'],
    timestampField: 'payment_verified_at',
  })
}

export async function verifyDelivery(requestId: string) {
  await transitionStatus(requestId, 'delivery_verified', {
    allowFrom: ['payment_verified'],
    timestampField: 'delivery_verified_at',
  })
}

export async function completeSafeTrading(requestId: string) {
  await transitionStatus(requestId, 'completed', {
    allowFrom: ['delivery_verified'],
    timestampField: 'completed_at',
  })
}

export async function markDisputed(requestId: string) {
  await transitionStatus(requestId, 'disputed', {
    allowFrom: [
      'pending',
      'accepted',
      'payment_verified',
      'delivery_verified',
    ],
  })
}

export async function sendGroupChatMessage(params: {
  conversationId: string
  content: string
}): Promise<MessageRow> {
  const trimmed = params.content.trim()
  if (!trimmed) throw new Error('Message cannot be empty')

  const { supabase, adminId } = await requireAdmin()

  const { data, error } = await supabase
    .from(Tables.messages)
    .insert({
      conversation_id: params.conversationId,
      sender_id: adminId,
      content: trimmed,
    })
    .select('id, conversation_id, sender_id, content, created_at, is_flagged')
    .single<MessageRow>()

  if (error) throw new Error(error.message)
  if (!data) throw new Error(rlsHint('Insert'))

  return data
}
