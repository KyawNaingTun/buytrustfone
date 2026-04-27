import { z } from 'zod'

export const sendMessageSchema = z.object({
  conversation_id: z.string().uuid(),
  content: z.string().min(1).max(5000),
})

export type SendMessageInput = z.infer<typeof sendMessageSchema>

export const conversationIdParamSchema = z.object({
  id: z.string().uuid(),
})

export type ConversationIdParam = z.infer<typeof conversationIdParamSchema>
