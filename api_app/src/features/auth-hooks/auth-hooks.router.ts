import { Router } from 'express'
import { asyncHandler } from '../../shared/utils/async-handler'
import { AuthHooksController } from './auth-hooks.controller'

const controller = new AuthHooksController()
export const authHooksRouter = Router()

// Raw body required for Standard Webhooks signature verification —
// the raw parser is registered for this path in app.ts BEFORE express.json()
authHooksRouter.post('/send-sms', asyncHandler(controller.sendSms))
