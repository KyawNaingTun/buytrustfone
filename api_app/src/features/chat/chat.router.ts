import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { validate } from '../../middleware/validate.middleware'
import { contactGuardMiddleware } from '../../middleware/contact-guard.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { ChatController } from './chat.controller'
import { sendMessageSchema } from './chat.schema'

const controller = new ChatController()
export const chatRouter = Router()

chatRouter.post(
  '/message',
  asyncHandler(authMiddleware),
  validate(sendMessageSchema),
  contactGuardMiddleware,
  asyncHandler(controller.sendMessage),
)

chatRouter.post(
  '/conversations/:id/read',
  asyncHandler(authMiddleware),
  asyncHandler(controller.markRead),
)
