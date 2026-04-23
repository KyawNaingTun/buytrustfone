import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { AiAgentController } from './ai-agent.controller'
import { aiAgentMessageSchema } from './ai-agent.schema'

const controller = new AiAgentController()
export const aiAgentRouter = Router()

aiAgentRouter.post(
  '/message',
  asyncHandler(authMiddleware),
  validate(aiAgentMessageSchema),
  asyncHandler(controller.sendMessage),
)
