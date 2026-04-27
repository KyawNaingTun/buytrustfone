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

const MESSAGE_SELECT =
  'id, conversation_id, sender_id, content, image_url, created_at, is_flagged'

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
    .select(MESSAGE_SELECT)
    .single<MessageRow>()

  if (error) throw new Error(error.message)
  if (!data) throw new Error(rlsHint('Insert'))

  return data
}

const CHAT_IMAGE_BUCKET = 'general'
const CHAT_IMAGE_FOLDER = 'chat-images'
const MAX_IMAGE_BYTES = 5 * 1024 * 1024
const ALLOWED_IMAGE_TYPES = new Set([
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
])

export async function sendGroupChatImage(formData: FormData): Promise<MessageRow> {
  const conversationId = formData.get('conversationId')
  const file = formData.get('image')
  const captionRaw = formData.get('caption')

  if (typeof conversationId !== 'string' || !conversationId) {
    throw new Error('Missing conversation id')
  }
  if (!(file instanceof File)) {
    throw new Error('No image file received')
  }
  if (file.size === 0) throw new Error('Image is empty')
  if (file.size > MAX_IMAGE_BYTES) {
    throw new Error('Image must be 5 MB or smaller')
  }
  if (!ALLOWED_IMAGE_TYPES.has(file.type)) {
    throw new Error('Unsupported image type')
  }

  const caption =
    typeof captionRaw === 'string' && captionRaw.trim().length > 0
      ? captionRaw.trim()
      : null

  const { supabase, adminId } = await requireAdmin()

  const ext = extensionFor(file)
  const objectPath = `${CHAT_IMAGE_FOLDER}/${conversationId}/${crypto.randomUUID()}.${ext}`

  const { error: uploadErr } = await supabase.storage
    .from(CHAT_IMAGE_BUCKET)
    .upload(objectPath, file, {
      contentType: file.type,
      upsert: false,
    })
  if (uploadErr) throw new Error(uploadErr.message)

  const { data: publicUrlData } = supabase.storage
    .from(CHAT_IMAGE_BUCKET)
    .getPublicUrl(objectPath)
  const imageUrl = publicUrlData.publicUrl

  const { data, error } = await supabase
    .from(Tables.messages)
    .insert({
      conversation_id: conversationId,
      sender_id: adminId,
      content: caption,
      image_url: imageUrl,
      type: 'image',
    })
    .select(MESSAGE_SELECT)
    .single<MessageRow>()

  if (error) {
    await supabase.storage.from(CHAT_IMAGE_BUCKET).remove([objectPath])
    throw new Error(error.message)
  }
  if (!data) throw new Error(rlsHint('Insert'))

  return data
}

function extensionFor(file: File): string {
  const fromName = file.name.includes('.')
    ? file.name.split('.').pop()?.toLowerCase()
    : null
  if (fromName && /^[a-z0-9]{2,5}$/.test(fromName)) return fromName
  switch (file.type) {
    case 'image/jpeg':
      return 'jpg'
    case 'image/png':
      return 'png'
    case 'image/webp':
      return 'webp'
    case 'image/gif':
      return 'gif'
    default:
      return 'bin'
  }
}
