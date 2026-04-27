import { z } from 'zod'

/**
 * Schema for the Supabase send-sms-hook payload.
 * https://supabase.com/docs/guides/auth/auth-hooks/send-sms-hook
 *
 * We only validate the fields we actually need (phone + otp). The full
 * `user` object has many optional fields we don't depend on.
 */
export const sendSmsHookPayloadSchema = z.object({
  user: z.object({
    id: z.string(),
    phone: z.string().min(1),
  }).passthrough(),
  sms: z.object({
    otp: z.string().regex(/^[0-9]{4,8}$/),
  }),
})

export type SendSmsHookPayload = z.infer<typeof sendSmsHookPayloadSchema>
