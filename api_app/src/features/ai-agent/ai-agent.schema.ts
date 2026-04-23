import { z } from 'zod'

export const aiAgentMessageSchema = z.object({
  session_id: z.string().uuid(),
  message: z.string().min(1).max(2000),
  image: z.string().optional(),
  history: z
    .array(
      z.object({
        role: z.enum(['user', 'assistant']),
        content: z.string(),
      }),
    )
    .default([]),
})

export type AiAgentMessageInput = z.infer<typeof aiAgentMessageSchema>
