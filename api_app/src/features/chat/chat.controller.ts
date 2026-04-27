import type { Request, Response } from 'express'
import { chatService } from './chat.service'
import { UnauthorizedError, ValidationError } from '../../shared/errors/http-errors'
import { conversationIdParamSchema, type SendMessageInput } from './chat.schema'

export class ChatController {
  sendMessage = async (req: Request, res: Response) => {
    if (!req.user) throw new UnauthorizedError()
    const { conversation_id, content } = req.body as SendMessageInput

    const message = await chatService.sendMessage({
      conversationId: conversation_id,
      senderId: req.user.id,
      content,
    })

    res.status(201).json({ data: message })
  }

  markRead = async (req: Request, res: Response) => {
    if (!req.user) throw new UnauthorizedError()
    const parsed = conversationIdParamSchema.safeParse(req.params)
    if (!parsed.success) throw new ValidationError('Invalid conversation id')

    await chatService.markConversationRead({
      conversationId: parsed.data.id,
      userId: req.user.id,
    })

    res.status(204).end()
  }
}
