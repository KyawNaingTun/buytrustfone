import { z } from 'zod'

export const createRequestSchema = z.object({
  conversation_id: z.string().uuid(),
  seller_id: z.string().uuid(),
})

export const disputeRequestSchema = z.object({
  reason: z.string().min(1).max(1000).optional(),
})

export const requestIdParamsSchema = z.object({
  id: z.string().uuid(),
})

export type CreateRequestInput = z.infer<typeof createRequestSchema>
export type DisputeRequestInput = z.infer<typeof disputeRequestSchema>

export const SafeTradingStatus = {
  pending: 'pending',
  accepted: 'accepted',
  rejected: 'rejected',
  paymentVerified: 'payment_verified',
  deliveryVerified: 'delivery_verified',
  completed: 'completed',
  disputed: 'disputed',
} as const

export type SafeTradingStatusValue =
  (typeof SafeTradingStatus)[keyof typeof SafeTradingStatus]
