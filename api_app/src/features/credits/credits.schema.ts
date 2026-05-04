import { z } from 'zod'
import { PaymentMethod } from './credits.constants'

export const createTopupSchema = z.object({
  package_id: z.string().uuid(),
  payment_method: z.enum([
    PaymentMethod.kbzpay,
    PaymentMethod.wavemoney,
    PaymentMethod.mpt,
    PaymentMethod.mytel,
    PaymentMethod.ooredoo,
    PaymentMethod.cash,
    PaymentMethod.agent,
  ]),
  payment_ref: z.string().min(1).max(200).optional(),
  screenshot_url: z.string().url().max(2000).optional(),
})

export const rejectTopupSchema = z.object({
  note: z.string().min(1).max(500),
})

export const transactionsQuerySchema = z.object({
  limit: z.coerce.number().int().min(1).max(200).default(50).optional(),
})

export type CreateTopupInput = z.infer<typeof createTopupSchema>
export type RejectTopupInput = z.infer<typeof rejectTopupSchema>
