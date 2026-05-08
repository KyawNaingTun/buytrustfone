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
  // Screenshot is the primary proof of payment — required.
  // payment_ref is preserved as optional metadata (admins can copy from it).
  screenshot_url: z.string().url().max(2000),
  payment_ref: z.string().min(1).max(200).optional(),
})

export const rejectTopupSchema = z.object({
  note: z.string().min(1).max(500),
})

export const transactionsQuerySchema = z.object({
  limit: z.coerce.number().int().min(1).max(200).default(50).optional(),
})

export const attributeReferralSchema = z.object({
  referral_code: z.string().trim().min(4).max(20),
})

export type CreateTopupInput = z.infer<typeof createTopupSchema>
export type RejectTopupInput = z.infer<typeof rejectTopupSchema>
export type AttributeReferralInput = z.infer<typeof attributeReferralSchema>
