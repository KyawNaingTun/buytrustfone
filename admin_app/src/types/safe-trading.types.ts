export type SafeTradingStatus =
  | 'pending'
  | 'accepted'
  | 'rejected'
  | 'payment_verified'
  | 'delivery_verified'
  | 'completed'
  | 'disputed'

export const SAFE_TRADING_STATUSES: SafeTradingStatus[] = [
  'pending',
  'accepted',
  'payment_verified',
  'delivery_verified',
  'completed',
  'rejected',
  'disputed',
]

export const ACTIVE_SAFE_TRADING_STATUSES: SafeTradingStatus[] = [
  'pending',
  'accepted',
  'payment_verified',
  'delivery_verified',
]

export type UserRef = {
  id: string
  name: string | null
  avatar_url: string | null
}

export type ConversationRef = {
  id: string
  is_group_chat: boolean | null
  device_id: string | null
}

export type SafeTradingListItem = {
  id: string
  status: SafeTradingStatus
  created_at: string | null
  payment_verified_at: string | null
  delivery_verified_at: string | null
  completed_at: string | null
  buyer_id: string | null
  seller_id: string | null
  admin_id: string | null
  conversation_id: string | null
  buyer: UserRef | null
  seller: UserRef | null
  admin: UserRef | null
}

export type SafeTradingDetail = SafeTradingListItem & {
  conversation: ConversationRef | null
}

export type MessageRow = {
  id: string
  conversation_id: string | null
  sender_id: string | null
  content: string | null
  image_url: string | null
  created_at: string | null
  is_flagged: boolean | null
}

export type ParticipantRole = 'buyer' | 'seller' | 'admin'
